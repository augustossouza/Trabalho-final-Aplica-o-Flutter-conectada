import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/validators.dart';
import '../../../data/models/book_model.dart';
import '../../../data/services/local_image_storage.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../viewmodels/book_viewmodel.dart';

class BookFormView extends StatefulWidget {
  const BookFormView({super.key, this.initialBook, this.bookId});
  final BookModel? initialBook;
  final String? bookId;

  @override
  State<BookFormView> createState() => _BookFormViewState();
}

class _BookFormViewState extends State<BookFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _author;
  late final TextEditingController _year;
  late final TextEditingController _notes;
  late ReadingStatus _status;
  String? _coverUrl;
  String? _localImagePath;
  final _imagePicker = ImagePicker();
  final _localImageStorage = LocalImageStorage();

  @override
  void initState() {
    super.initState();
    final book = widget.initialBook;
    _title = TextEditingController(text: book?.title ?? '');
    _author = TextEditingController(text: book?.author ?? '');
    _year = TextEditingController(text: book?.year?.toString() ?? '');
    _notes = TextEditingController(text: book?.notes ?? '');
    _status = book?.status ?? ReadingStatus.notStarted;
    _coverUrl = book?.coverUrl;
    _localImagePath = book?.localImagePath;
  }

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _year.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _imagePicker.pickImage(
        source: source,
        imageQuality: 72,
        maxWidth: 1200,
      );
      if (file != null && mounted) {
        final savedPath = await _localImageStorage.saveCover(file);
        if (mounted) setState(() => _localImagePath = savedPath);
      }
    } on PlatformException catch (error) {
      if (mounted) {
        final message = switch (error.code) {
          'camera_access_denied' => 'A permissão da câmera foi negada. Escolha uma imagem da galeria ou continue sem foto.',
          'photo_access_denied' || 'photo_access_denied_limited' => 'O acesso à galeria foi negado. Tente a câmera ou continue sem foto.',
          'no_available_camera' => 'Não há câmera disponível neste dispositivo. Escolha uma imagem da galeria ou continue sem foto.',
          _ => 'Não foi possível acessar a imagem. Você pode tentar a outra opção ou continuar sem foto.',
        };
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível guardar a capa localmente. Tente outra imagem ou continue sem foto.',
            ),
          ),
        );
      }
    }
  }

  void _showImageOptions() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Fotografar capa'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Escolher da galeria'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Continuar sem foto'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final viewModel = context.watch<BookViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialBook == null ? 'Adicionar livro' : 'Editar livro',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(),
              ),
              validator: (value) => Validators.requiredText(value, 'o título'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _author,
              decoration: const InputDecoration(
                labelText: 'Autor',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _year,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Ano',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  Validators.isValidYear(value ?? '') ? null : 'Ano inválido.',
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ReadingStatus>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Status de leitura',
                border: OutlineInputBorder(),
              ),
              items: ReadingStatus.values
                  .map(
                    (status) => DropdownMenuItem(
                      value: status,
                      child: Text(status.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Observações',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _showImageOptions,
              icon: const Icon(Icons.add_a_photo),
              label: Text(
                _localImagePath == null ? 'Adicionar capa' : 'Capa selecionada',
              ),
            ),
            if (_localImagePath != null) ...[
              const SizedBox(height: 8),
              Text(
                'Capa salva apenas neste dispositivo; não será enviada para a nuvem.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(_localImagePath!),
                  height: 180,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox(
                    height: 80,
                    child: Center(child: Text('Capa local indisponível.')),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('saveBookButton'),
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                final book = BookModel(
                  id: widget.bookId ?? '',
                  title: _title.text.trim(),
                  author: _author.text.trim(),
                  year: _year.text.trim().isEmpty
                      ? null
                      : int.tryParse(_year.text.trim()),
                  coverUrl: _coverUrl,
                  status: _status,
                  notes: _notes.text.trim(),
                  localImagePath: _localImagePath,
                );
                final uid = auth.currentUid;
                if (uid == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Sua sessão expirou. Entre novamente.'),
                    ),
                  );
                  return;
                }
                final ok = await viewModel.save(uid, book, id: widget.bookId);
                if (ok && context.mounted) Navigator.pop(context);
              },
              child: const Text('Salvar livro'),
            ),
          ],
        ),
      ),
    );
  }
}
