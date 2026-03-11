import 'dart:convert';

import 'package:flutter/material.dart';

import 'src/models/thai_id_card_data.dart';
import 'src/services/thai_id_card_reader_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ThaiIdReaderApp());
}

class ThaiIdReaderApp extends StatelessWidget {
  const ThaiIdReaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Thai ID Reader',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const ReaderPage(),
    );
  }
}

class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key});

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final ThaiIdCardReaderService _service = ThaiIdCardReaderService();
  bool _loading = false;
  String _status = 'กดปุ่มเพื่อค้นหาเครื่องอ่านบัตร';
  ThaiIdCardData? _data;
  List<Map<Object?, Object?>> _readers = const [];

  Future<void> _scanReaders() async {
    setState(() {
      _loading = true;
      _status = 'กำลังค้นหาเครื่องอ่านบัตร...';
    });

    try {
      final readers = await _service.listConnectedReaders();
      setState(() {
        _readers = readers;
        _status = readers.isEmpty
            ? 'ไม่พบเครื่องอ่านบัตร (USB)'
            : 'พบเครื่องอ่านบัตร ${readers.length} ตัว';
      });
    } catch (e) {
      setState(() => _status = 'อ่านรายการเครื่องอ่านไม่ได้: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _readCard() async {
    setState(() {
      _loading = true;
      _status = 'กำลังอ่านข้อมูลจากบัตร...';
    });

    try {
      final data = await _service.readCard(
        readerId: _readers.isEmpty ? null : _readers.first['id']?.toString(),
      );
      setState(() {
        _data = data;
        _status = 'อ่านบัตรสำเร็จ';
      });
    } catch (e) {
      setState(() => _status = 'อ่านบัตรไม่สำเร็จ: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thai National ID Reader')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(_status),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(
                  onPressed: _loading ? null : _scanReaders,
                  child: const Text('ค้นหาเครื่องอ่านบัตร'),
                ),
                FilledButton(
                  onPressed: _loading ? null : _readCard,
                  child: const Text('อ่านบัตรประชาชน'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_readers.isNotEmpty) ...[
              const Text('เครื่องอ่านที่พบ:'),
              ..._readers.map((reader) => Text('- ${reader['name']} (${reader['id']})')),
              const Divider(height: 24),
            ],
            if (_data != null) _CardView(data: _data!),
          ],
        ),
      ),
    );
  }
}

class _CardView extends StatelessWidget {
  const _CardView({required this.data});

  final ThaiIdCardData data;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (data.photoBase64 != null && data.photoBase64!.isNotEmpty)
              Image.memory(base64Decode(data.photoBase64!), height: 160),
            Text('เลขบัตร: ${data.citizenId}'),
            Text('ชื่อ-สกุล: ${data.titleTh}${data.firstNameTh} ${data.lastNameTh}'),
            Text('Name: ${data.firstNameEn} ${data.lastNameEn}'),
            Text('เกิด: ${data.dateOfBirth} / เพศ: ${data.gender}'),
            Text('ที่อยู่: ${data.address}'),
            Text('หน่วยงานออกบัตร: ${data.issuer}'),
            Text('ออกบัตร: ${data.issueDate} / หมดอายุ: ${data.expiryDate}'),
          ],
        ),
      ),
    );
  }
}
