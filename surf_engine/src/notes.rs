//! Soft flags ("notes") for hours that are already surfable.
//!
//! A note never changes bare min `surfable` or the score: it is the warning to `reasons`' error.
//! Rust only collects them per hour (`HourEval::notes` -> `Session::hourly_notes`);
//! any summarising happens downstream.

use serde::Serialize;

// Everything this module needs from the engine. Child modules can see their parent's
// private items, so nothing in the engine had to be made pub for this.
use super::{angdiff, heavy_power, ideal_power, Spot, WindRel, LAST_LIGHT_DEG, OFFSHORE_CLEAN_KN};

// ==================== THRESHOLDS ====================
// Most "bad" notes fire when a value is CLOSE to a hard limit but has not crossed it.
pub const NOTE_NEAR_LIMIT: f64 = 0.75; // windy / edge_of_window: >= 75% of the limit
pub const NOTE_SMALL_MARGIN: f64 = 1.25; // small: within 25% above the minimum
pub const NOTE_GUSTY_DELTA_KN: f64 = 10.0; // gusty: gusts exceed the mean wind by this much
pub const NOTE_ONSHORE_KN: f64 = 6.0; // onshore: at least this much onshore wind
pub const NOTE_MESSY_CLEAN: f64 = 0.55; // messy: clean_ratio below this
pub const NOTE_CLEAN_CLEAN: f64 = 0.85; // clean: clean_ratio at or above this

// ==================== TYPES ====================
#[derive(Serialize, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Debug)]
#[serde(rename_all = "snake_case")]
pub enum Note {
    // ---- bad (warnings) ----
    Small,
    Heavy,
    Windy,
    Gusty,
    Onshore,
    Messy,
    ShortPeriod,
    EdgeOfWindow,
    LowLight,
    // ---- good ----
    Offshore,
    Clean,
    // IdealPeriod,
    IdealPower,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Polarity {
    Good,
    Bad,
}

impl Note {
    // Exhaustive on purpose: adding a variant forces a good/bad decision.
    pub fn polarity(self) -> Polarity {
        match self {
            Note::Offshore 
            | Note::Clean 
                // | Note::IdealPeriod 
            | Note::IdealPower => Polarity::Good,
            Note::Small
            | Note::Heavy
            | Note::Windy
            | Note::Gusty
            | Note::Onshore
            | Note::Messy
            | Note::ShortPeriod
            | Note::EdgeOfWindow
            | Note::LowLight => Polarity::Bad,
        }
    }
}

#[derive(Serialize, Clone, Debug)]
pub struct HourNotes {
    pub good: Vec<Note>,
    pub bad: Vec<Note>,
}

// ==================== WHEN EACH NOTE FIRES ====================
pub(super) fn wave_notes(
    spot: &Spot,
    hs: f64,
    period: f64,
    direction: f64,
    power_kw_m: f64,
    clean_ratio: f64,
    max_angle: f64,
) -> Vec<Note> {
    let mut notes = Vec::new();

    let small_by_hs = hs < spot.min_hs * NOTE_SMALL_MARGIN;
    let small_by_power = spot
        .min_power_kw_m
        .is_some_and(|m| power_kw_m < m * NOTE_SMALL_MARGIN);
    if small_by_hs || small_by_power {
        notes.push(Note::Small);
    }

    if power_kw_m > heavy_power(spot) {
        notes.push(Note::Heavy); // same trigger as the score cap in final_score()
    } else if power_kw_m >= ideal_power(spot) {
        notes.push(Note::IdealPower);
    }

    if period < spot.ideal_period.0 {
        notes.push(Note::ShortPeriod);
    } 
    // it's not like the period can be too long... so if it's ideal period that just means it's baseline surfable, thus exists in the database and idgaf
    // else if period <= spot.ideal_period.1 {
    //     notes.push(Note::IdealPeriod);
    // }

    if angdiff(direction, spot.facing).abs() > NOTE_NEAR_LIMIT * max_angle {
        notes.push(Note::EdgeOfWindow);
    }

    if clean_ratio < NOTE_MESSY_CLEAN {
        notes.push(Note::Messy);
    } else if clean_ratio >= NOTE_CLEAN_CLEAN {
        notes.push(Note::Clean);
    }

    notes
}

pub(super) fn wind_notes(spot: &Spot, rel: WindRel, wind_kn: f64, peak_kn: f64) -> Vec<Note> {
    let mut notes = Vec::new();

    // same speed/limit pairing the hard "too strong" rules use
    let (speed, cap) = match rel {
        WindRel::Onshore => (wind_kn, spot.max_onshore_kn),
        WindRel::Offshore => (peak_kn, spot.max_offshore_kn),
        WindRel::Cross => (wind_kn, spot.max_crossshore_kn),
    };
    if speed >= NOTE_NEAR_LIMIT * cap {
        notes.push(Note::Windy);
    }
    if peak_kn - wind_kn >= NOTE_GUSTY_DELTA_KN {
        notes.push(Note::Gusty);
    }
    match rel {
        WindRel::Onshore if wind_kn >= NOTE_ONSHORE_KN => notes.push(Note::Onshore),
        WindRel::Offshore if peak_kn <= OFFSHORE_CLEAN_KN => notes.push(Note::Offshore),
        _ => {}
    }

    notes
}

// Sun is down but still inside usable twilight (below LAST_LIGHT_DEG it is excluded outright).
pub(super) fn light_notes(elevation_deg: f64) -> Vec<Note> {
    if elevation_deg > LAST_LIGHT_DEG && elevation_deg < 0.0 {
        vec![Note::LowLight]
    } else {
        Vec::new()
    }
}

// ==================== PLUMBING ====================
/// Merge note lists from the different decisions: enum order, no duplicates.
pub(super) fn merge(parts: &[&[Note]]) -> Vec<Note> {
    let mut all: Vec<Note> = parts.iter().flat_map(|p| p.iter().copied()).collect();
    all.sort();
    all.dedup();
    all
}

/// Split one hour's notes into good/bad. `None` when there are no notes (hour is omitted).
pub(super) fn hour_notes(notes: &[Note]) -> Option<HourNotes> {
    if notes.is_empty() {
        return None;
    }
    let (good, bad): (Vec<Note>, Vec<Note>) = notes
        .iter()
        .copied()
        .partition(|n| n.polarity() == Polarity::Good);
    Some(HourNotes { good, bad })
}