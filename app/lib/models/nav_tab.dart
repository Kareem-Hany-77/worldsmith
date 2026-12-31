import 'package:flutter/material.dart';

/// The three places of the app, in the order of the bottom bar.
enum NavTab {
  atlas('ATLAS', Icons.explore_outlined),
  chronicle('CHRONICLE', Icons.menu_book_outlined),
  newWorld('NEW WORLD', Icons.auto_awesome_outlined);

  const NavTab(this.label, this.icon);

  final String label;
  final IconData icon;
}
