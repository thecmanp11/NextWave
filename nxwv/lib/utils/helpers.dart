String convertMilitaryToTimeFormat(int hour) {
  if (hour < 12) {
    return '${hour}am';
  } else if (hour == 12) {
    return 'Noon';
  } else {
    return '${hour - 12}pm';
  }
}
