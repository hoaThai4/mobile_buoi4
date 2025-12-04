import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';

class CreateScheduleScreen extends StatefulWidget {
  const CreateScheduleScreen({super.key});

  @override
  State<CreateScheduleScreen> createState() => _CreateScheduleScreenState();
}

class _CreateScheduleScreenState extends State<CreateScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectCtrl = TextEditingController();
  final _roomCtrl = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  final _codeCtrl = TextEditingController();
  final List<String> _codes = [];
  bool _loading = false;

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _roomCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (t != null) setState(() => _time = t);
  }

  Future<void> _addCode() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() { _codes.add(code); _codeCtrl.clear(); });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null || _time == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chọn ngày và giờ')));
      return;
    }
    if (_codes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thêm ít nhất một mã học sinh')));
      return;
    }
    setState(() => _loading = true);
    try {
      final dataService = context.read<DataService>();
      final dt = DateTime(_date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);
      // For each code, try to resolve to a user via users collection then add schedule with studentId
      final usersSnapshot = await dataService.usersStream().first;
      for (final code in _codes) {
        final matched = usersSnapshot.docs.where((d) => (d.data()['studentCode'] as String?) == code);
        if (matched.isNotEmpty) {
          final userDoc = matched.first;
          await dataService.addSchedule({
            'studentId': userDoc.id,
            'subject': _subjectCtrl.text.trim(),
            'date': dt,
            'time': '${_time!.format(context)}',
            'room': _roomCtrl.text.trim(),
            'createdAt': DateTime.now(),
          });
        }
      }
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tạo lịch học')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _subjectCtrl,
                decoration: const InputDecoration(labelText: 'Môn học'),
                validator: (v) => (v==null||v.isEmpty)?'Nhập môn học':null,
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: Text(_date==null? 'Chưa chọn ngày' : '${_date!.toLocal()}'.split(' ')[0])),
                TextButton(onPressed: _pickDate, child: const Text('Chọn ngày')),
              ]),
              Row(children: [
                Expanded(child: Text(_time==null? 'Chưa chọn giờ' : _time!.format(context))),
                TextButton(onPressed: _pickTime, child: const Text('Chọn giờ')),
              ]),
              TextFormField(controller: _roomCtrl, decoration: const InputDecoration(labelText: 'Phòng')), 
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: TextField(controller: _codeCtrl, decoration: const InputDecoration(labelText: 'Mã học sinh'))),
                IconButton(onPressed: _addCode, icon: const Icon(Icons.add))
              ]),
              Wrap(spacing: 8, children: _codes.map((c) => Chip(label: Text(c))).toList()),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _loading?null:_submit, child: _loading?const CircularProgressIndicator():const Text('Tạo lịch'))),
            ],
          ),
        ),
      ),
    );
  }
}
