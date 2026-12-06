import 'package:flutter/material.dart';
import 'package:nxwv/utils/constants.dart';
import 'package:nxwv/widgets/launch_url.dart';

class AboutUs extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(28),
            child: Text("""
NextWave was designed and created out of personal convenience for myself. It's tiring to be checking Surfline, Windy, etc. just to see IF there MIGHT be some swellaki rolling in, WHERE it will be coming and most importantly, WHEN. Most surf software is developed for Americans and Australians assuming ocean spots will be constantly on, but in the Med, this isn't how it works. On top of this, I'm using Mediterranean specific data.

This is still v1; v2 will have notifications sent to you when there are surfable days coming to specific spots you are interested in so you won't have to be constantly scanning. 
NextWave will scan for you!
Then once you get the alert, you can check the other sites/sources to confirm and ultimately decide if you want to go surf.

I am not trying to blow up any spots... I don't want to bring the Vouliagmeni nightmare to the rest of Greece. So any tips to keep this local, but still useful are welcome.

*Be aware of the implications of your actions when you share this secret with anyone.*

As this is a passion project, I am paying for all the infrastructure myself and would love any help to keep it running so please donate if you find NextWave useful :')
"""),
          ),

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Donate here:',
              style: NwTextStyles.subtitle,
            ),
          ),

          // Donation Links
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // REVOLUT
              LaunchUrl(
                // https://revolut.me/copilotapp
                urlScheme: 'https',
                urlHost: 'revolut.me',
                urlPath: 'copilotapp',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 66,
                    width: 132,
                    child: Transform.scale(
                      scale: 1.3, // Increase to zoom in more on the center
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/images/3party/revolut.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),

              // PAYPAL
              LaunchUrl(
                // https://www.paypal.com/qrcodes/p2pqrc/3GZGC33LXYCXY
                // paypal.me/claytonkpreston
                urlScheme: 'https',
                urlHost: 'paypal.me',
                urlPath: 'claytonkpreston',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 66,
                    width: 132,
                    child: Transform.scale(
                      scale: 1, // Increase to zoom in more on the center
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/images/3party/paypal.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),

              // VENMO
              LaunchUrl(
                // https://venmo.com/u/CPreston11
                urlScheme: 'https',
                urlHost: 'venmo.com',
                urlPath: 'u/CPreston11',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 66,
                    width: 132,
                    child: Transform.scale(
                      scale: 1, // Increase to zoom in more on the center
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/images/3party/venmo.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 18),
        ],
      ),
    );
  }
}
