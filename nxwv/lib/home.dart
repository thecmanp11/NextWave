import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:nxwv/about_us/ui/about_us.dart';
import 'package:nxwv/utils/constants.dart';
import 'package:nxwv/surf_events/scrolls/surf_event_grid.dart';
import 'package:nxwv/surf_events/ui/surf_event_filters.dart';
import 'package:nxwv/widgets/bottom_sheet.dart';
import 'package:nxwv/widgets/multicolor_hamburger_icon.dart';
import 'package:nxwv/widgets/surfability_ratings.dart';

class HomeBase extends StatefulWidget {
  const new({super.key});

  @override
  State<HomeBase> createState() => _HomeBaseState();
}

class _HomeBaseState extends State<HomeBase> {
  bool _showBottom = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        flexibleSpace: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [kNwBkg, kNwBkg.withValues(alpha: 0.0)],
              ),
            ),
          ),
        ),

        centerTitle: true,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'NX🧿WV',
            maxLines: 1,
            softWrap: false,
            style: NwTextStyles.title.c(kNwMint).bold().copyWith(fontSize: 44),
          ),
        ),
        leading: Image.asset(
          'assets/images/logo/next_wave_white.png',
          width: 200,
          height: 200,
          fit: BoxFit.contain,
        ),

        actions: [
          // FILTERS
          IconButton(
            tooltip: _showBottom ? 'Hide filter bar' : 'Show filter bar',
            icon: Icon(
              _showBottom
                  ? Icons.filter_list_off_rounded
                  : Icons.filter_list_rounded,
              color: _showBottom
                  ? kNwSurf.withValues(alpha: 0.66)
                  : kNwPeri.withValues(alpha: 0.66),
            ),
            onPressed: () {
              setState(() => _showBottom = !_showBottom);
            },
          ),

          // MENU
          Builder(
            builder: (context) => IconButton(
              // icon: const Icon(Icons.menu),
              icon: MultiColorHamburgerIcon(),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],

        bottom: _showBottom
            ? const PreferredSize(
                preferredSize: Size.fromHeight(48),
                child: SurfEventFilters(),
              )
            : null,
      ),
      endDrawer: HomeBaseDrawer(),

      body: Column(
        children: [
          SizedBox(height: _showBottom ? 88 : 66),
          SurfEventGrid(),
        ],
      ),
    );
  }
}

class HomeBaseDrawer extends StatelessWidget {
  const new({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.75,
      backgroundColor: kNwBkg,
      child: SafeArea(
        child: ListView(
          children: [
            // HEADER
            Image.asset(
              'assets/images/logo/next_wave_white.png',
              width: 200,
              height: 200,
              fit: BoxFit.contain,
            ),
            Text('Surfability Ratings', style: NwTextStyles.title),
            SurfabilityRatings(),
            SizedBox(height: 44),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About'),
              onTap: () {
                // Navigator.pop(context); // closes the drawer
                NWBottomSheet.show(
                  context,
                  title: 'About Us',
                  child: AboutUs(),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Data Sources'),
              onTap: () {
                Navigator.pop(context); // closes the drawer
                // TODO: pop up bottom sheet
              },
            ),
          ],
        ),
      ),
    );
  }
}
