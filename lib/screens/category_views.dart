import 'package:flutter/material.dart';
import 'category_screen.dart';

class GoldCurrencyScreen extends StatelessWidget {
  const GoldCurrencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryScreen(initialCategory: 'Gold Currency');
  }
}

class SportsScreen extends StatelessWidget {
  const SportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryScreen(initialCategory: 'Sports');
  }
}

class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryScreen(initialCategory: 'Health');
  }
}

class ScienceScreen extends StatelessWidget {
  const ScienceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryScreen(initialCategory: 'Science');
  }
}

class TrendingScreen extends StatelessWidget {
  const TrendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryScreen(initialCategory: 'Trending');
  }
}
