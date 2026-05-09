import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'app_card.dart';

const String _testBannerUnitId = 'ca-app-pub-3940256099942544/6300978111';

class AdCard extends StatefulWidget {
  const AdCard({super.key});

  @override
  State<AdCard> createState() => _AdCardState();
}

class _AdCardState extends State<AdCard> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    _bannerAd = BannerAd(
      adUnitId: _testBannerUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          debugPrint('AdCard loaded banner ad: ${ad.adUnitId}');
          if (!mounted) return;
          setState(() {
            _isLoaded = true;
            _loadError = null;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('AdCard failed to load banner ad: $error');
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _isLoaded = false;
            _loadError = error.message;
          });
          _bannerAd = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _bannerAd;

    return AppCard(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      clipBehavior: Clip.antiAlias,
      child: Center(
        child: _isLoaded && banner != null
            ? SizedBox(
                width: banner.size.width.toDouble(),
                height: banner.size.height.toDouble(),
                child: AdWidget(ad: banner),
              )
            : SizedBox(
                height: AdSize.banner.height.toDouble(),
                child: Center(
                  child: _loadError == null
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          'Ad unavailable',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                ),
              ),
      ),
    );
  }
}
