import 'package:flutter/material.dart';

class FeatureSpec {
  const FeatureSpec(this.title, this.subtitle, this.icon,
      {this.endpoint, this.actionLabel = 'Load from MOSAIC'});
  final String title;
  final String subtitle;
  final IconData icon;
  final String? endpoint;
  final String actionLabel;
}

const puzzleFeatures = <FeatureSpec>[
  FeatureSpec(
      'Daily puzzle', 'A new tactical challenge every day.', Icons.today,
      endpoint: 'puzzles/daily'),
  FeatureSpec('Puzzle Rush',
      'Solve as many positions as you can before three strikes.', Icons.bolt,
      endpoint: 'puzzles/rush/stats'),
  FeatureSpec('Survival', 'Keep solving accurately and build your streak.',
      Icons.shield_outlined,
      endpoint: 'puzzles/stats'),
  FeatureSpec('Custom tactics',
      'Choose themes and a rating range for your next puzzle.', Icons.tune,
      endpoint: 'puzzles/themes'),
  FeatureSpec('Mini Mates',
      'Learn checkmate patterns through bite-sized levels.', Icons.extension),
  FeatureSpec('Puzzle history',
      'Review your recent attempts and rating changes.', Icons.history,
      endpoint: 'puzzles/history'),
];

const socialFeatures = <FeatureSpec>[
  FeatureSpec('Friends', 'Find players, accept requests and challenge friends.',
      Icons.people_alt_outlined,
      endpoint: 'api/friends'),
  FeatureSpec(
      'Direct messages',
      'Continue conversations with your chess friends.',
      Icons.chat_bubble_outline,
      endpoint: 'api/messages'),
  FeatureSpec('Notifications', 'Challenges, friend requests and game updates.',
      Icons.notifications_none,
      endpoint: 'api/notifications'),
  FeatureSpec('Leaderboard', 'Compare ratings across time controls.',
      Icons.leaderboard_outlined,
      endpoint: 'api/leaderboard?mode=rapid&limit=50'),
];

const communityFeatures = <FeatureSpec>[
  FeatureSpec('Community feed', 'Posts, shared games, reactions and comments.',
      Icons.forum_outlined,
      endpoint: 'posts?limit=20'),
  FeatureSpec('Clubs', 'Find a club, join with a code or start your own.',
      Icons.groups_outlined,
      endpoint: 'api/clubs'),
  FeatureSpec('Tournaments', 'Browse Swiss, Round Robin and Knockout events.',
      Icons.emoji_events_outlined,
      endpoint: 'api/tournaments'),
  FeatureSpec(
      'Nearby players',
      'Discover nearby players when you choose to appear.',
      Icons.location_on_outlined,
      endpoint: 'api/nearby/players'),
];

const menuFeatures = <FeatureSpec>[
  FeatureSpec(
      'My profile',
      'Ratings, recent games, followers and profile details.',
      Icons.person_outline,
      endpoint: 'api/profile'),
  FeatureSpec('Statistics',
      'Rating progression, results and performance by colour.', Icons.insights,
      endpoint: 'api/profile'),
  FeatureSpec('Game history',
      'Revisit completed games and open their analysis.', Icons.history),
  FeatureSpec('Bots', 'Choose a rated opponent or set a custom bot strength.',
      Icons.smart_toy_outlined,
      endpoint: 'api/bots'),
  FeatureSpec('Watch games', 'Follow active games and spectate by game code.',
      Icons.visibility_outlined,
      endpoint: 'api/games/active'),
  FeatureSpec(
      'Board & pieces',
      'Preview board themes, piece sets and move settings.',
      Icons.palette_outlined),
  FeatureSpec(
      'Settings',
      'Notifications, privacy, security and account preferences.',
      Icons.settings_outlined),
  FeatureSpec('Help & news', 'Read the latest MOSAIC updates and chess news.',
      Icons.newspaper_outlined,
      endpoint: 'news'),
];
