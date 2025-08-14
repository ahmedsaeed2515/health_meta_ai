import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import '../auth/auth_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cached_network_image/cached_network_image.dart';

class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return IntroductionScreen(
      globalBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
      pages: <PageViewModel>[
        PageViewModel(
          title: tr('intro_title_1'),
          body: tr('intro_desc_1'),
          image: CachedNetworkImage(
            imageUrl: 'https://picsum.photos/seed/health_intro1/400/200',
            height: 200,
            placeholder: (_, __) => Icon(Icons.image,
                size: 80, color: Theme.of(context).colorScheme.primary),
            errorWidget: (_, __, ___) => Icon(Icons.image_not_supported,
                size: 80, color: Theme.of(context).colorScheme.onSurface),
          ),
        ),
        PageViewModel(
          title: tr('intro_title_2'),
          body: tr('intro_desc_2'),
          image: CachedNetworkImage(
            imageUrl: 'https://picsum.photos/seed/health_intro2/400/200',
            height: 200,
            placeholder: (_, __) => Icon(Icons.image,
                size: 80, color: Theme.of(context).colorScheme.primary),
            errorWidget: (_, __, ___) => Icon(Icons.image_not_supported,
                size: 80, color: Theme.of(context).colorScheme.onSurface),
          ),
        ),
        PageViewModel(
          title: tr('intro_title_3'),
          body: tr('intro_desc_3'),
          image: CachedNetworkImage(
            imageUrl: 'https://picsum.photos/seed/health_intro3/400/200',
            height: 200,
            placeholder: (_, __) => Icon(Icons.image,
                size: 80, color: Theme.of(context).colorScheme.primary),
            errorWidget: (_, __, ___) => Icon(Icons.image_not_supported,
                size: 80, color: Theme.of(context).colorScheme.onSurface),
          ),
        ),
        PageViewModel(
          title: tr('intro_title_4'),
          body: tr('intro_desc_4'),
          image: CachedNetworkImage(
            imageUrl: 'https://picsum.photos/seed/health_intro4/400/200',
            height: 200,
            placeholder: (_, __) => Icon(Icons.image,
                size: 80, color: Theme.of(context).colorScheme.primary),
            errorWidget: (_, __, ___) => Icon(Icons.image_not_supported,
                size: 80, color: Theme.of(context).colorScheme.onSurface),
          ),
        ),
      ],
      onDone: () {
        Navigator.of(
          context,
        ).pushReplacement(
            MaterialPageRoute(builder: (_) => const AuthScreen()));
      },
      showSkipButton: true,
      skip: Text(tr('skip'),
          style: TextStyle(color: Theme.of(context).colorScheme.primary)),
      next: Icon(Icons.arrow_forward,
          color: Theme.of(context).colorScheme.primary),
      done: Text(tr('get_started'),
          style: TextStyle(color: Theme.of(context).colorScheme.primary)),
      dotsDecorator: DotsDecorator(
        activeColor: Theme.of(context).colorScheme.primary,
        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24),
        size: const Size(10, 10),
        activeSize: const Size(22, 10),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25.0),
        ),
      ),
    );
  }
}
