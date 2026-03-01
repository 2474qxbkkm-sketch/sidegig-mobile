import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ExpertFeedScreen extends StatefulWidget {
  const ExpertFeedScreen({super.key});

  @override
  State<ExpertFeedScreen> createState() => _ExpertFeedScreenState();
}

class _ExpertFeedScreenState extends State<ExpertFeedScreen> {
  bool _loading = true;
  List<dynamic> _gigs = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await Supabase.instance.client
        .from('sidegigs')
        .select()
        .eq('status', 'open')
        .order('created_at', ascending: false);

    setState(() {
      _gigs = res;
      _loading = false;
    });
  }

  Future<void> _accept(String id) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    await Supabase.instance.client.from('sidegigs').update({
      'expert_id': user.id,
      'status': 'accepted',
    }).eq('id', id);

    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Open Gigs')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _gigs.length,
              itemBuilder: (context, index) {
                final gig = _gigs[index];
                return ListTile(
                  title: Text(gig['problem_description']),
                  subtitle: Text('£${gig['budget']}'),
                  trailing: FilledButton(
                    onPressed: () => _accept(gig['id']),
                    child: const Text('Accept'),
                  ),
                );
              },
            ),
    );
  }
}
