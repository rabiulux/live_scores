import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() async {
    final size =
    await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
      MediaQuery.of(context).size.width.truncate(),
    );

    if (size == null) return;

    _bannerAd = BannerAd(
      adUnitId: "ca-app-pub-3940256099942544/9214589741", // test id
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint('Ad failed: $error');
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
    return Scaffold(
      appBar: AppBar(
        title:
        Text('Live Scores ${FirebaseAuth.instance.currentUser?.email ?? ""}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isAdLoaded && _bannerAd != null)
            SizedBox(
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('football_scores')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No matches found"));
                }

                final matches = snapshot.data!.docs
                    .map((e) => FootballMatch.fromJson(e.data()))
                    .toList();

                return BuildListView(footballMatches: matches);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class BuildListView extends StatelessWidget {
  const BuildListView({super.key, required this.footballMatches});

  final List<FootballMatch> footballMatches;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: footballMatches.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final match = footballMatches[index];
        return ListTile(
          leading: CircleAvatar(
            radius: 8,
            backgroundColor:
            match.is_running ? Colors.green : Colors.grey,
          ),
          title: Text('${match.team1_name} vs ${match.team2_name}'),
          subtitle: Text('Winner: ${match.winner_team}'),
          trailing:
          Text('${match.team1_score}:${match.team2_score}'),
        );
      },
    );
  }
}


class FootballMatch {
  final String team1_name;
  final String team2_name;
  final int team1_score;
  final int team2_score;
  final bool is_running;
  final String winner_team;

  FootballMatch({
    required this.team1_name,
    required this.team2_name,
    required this.team1_score,
    required this.team2_score,
    required this.is_running,
    required this.winner_team,
  });

  factory FootballMatch.fromJson(Map<String, dynamic> json) {
    return FootballMatch(
      team1_name: json['team1_name'] ?? '',
      team2_name: json['team2_name'] ?? '',
      team1_score: (json['team1_score'] ?? 0).toInt(),
      team2_score: (json['team2_score'] ?? 0).toInt(),
      is_running: json['is_running'] ?? false,
      winner_team: json['winner_team'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'team1_name': team1_name,
      'team2_name': team2_name,
      'team1_score': team1_score,
      'team2_score': team2_score,
      'is_running': is_running,
      'winner_team': winner_team,
    };
  }
}
