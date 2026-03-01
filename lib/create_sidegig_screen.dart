import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateSideGigScreen extends StatefulWidget {
  const CreateSideGigScreen({super.key});

  @override
  State<CreateSideGigScreen> createState() => _CreateSideGigScreenState();
}

class _CreateSideGigScreenState extends State<CreateSideGigScreen> {
  final _desc = TextEditingController();
  final _budget = TextEditingController(text: '50');
  final _timeEst = TextEditingController(text: '30 minutes');

  bool _loading = false;
  String? _error;
  String? _createdId;

  @override
  void dispose() {
    _desc.dispose();
    _budget.dispose();
    _timeEst.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() {
      _loading = true;
      _error = null;
      _createdId = null;
    });

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('Not logged in.');

      final res = await Supabase.instance.client
          .from('sidegigs')
          .insert({
            'buyer_id': user.id,
            'problem_description': _desc.text.trim(),
            'budget': int.tryParse(_budget.text) ?? 0,
            'time_est': _timeEst.text.trim(),
            'status': 'open',
          })
          .select('id')
          .single();

      setState(() {
        _createdId = res['id'];
      });
    } catch (e) {
      setState(() => _error = 'Could not create gig.');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create SideGig')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _desc,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'What do you need help with?',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _budget,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Budget (£)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _timeEst,
              decoration: const InputDecoration(labelText: 'Time estimate'),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (_createdId != null)
              Text('Created ✅\n$_createdId'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loading ? null : _create,
              child: Text(_loading ? 'Creating...' : 'Post SideGig'),
            ),
          ],
        ),
      ),
    );
  }
}
