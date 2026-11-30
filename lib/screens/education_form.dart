import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _endDateFieldKey = GlobalKey<FormFieldState<DateTime>>();

  String _institutionName = "";
  String _description = "";
  String _thumbnail = "";
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isOngoing = false;
  bool _isSubmitting = false;

  String _formatDate(DateTime? date) {
    if (date == null) return "";
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    setState(() {
      _isSubmitting = true;
    });

    final token = context.read<AuthState>().token!;
    final newEducation = Education(
      institutionName: _institutionName.trim(),
      description: _description.trim(),
      thumbnail: _thumbnail,
      startedAt: _startDate!,
      endedAt: _isOngoing ? null : _endDate,
      isOngoing: _isOngoing,
    );

    try {
      await context.read<ApiClient>().createEducation(
        newEducation,
        token: token,
      );
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Pendidikan berhasil ditambahkan!'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nama Institusi: ${_institutionName.trim()}'),
                  Text('Deskripsi: ${_description.trim()}'),
                  if (_thumbnail.isNotEmpty) Text('Thumbnail: $_thumbnail'),
                  Text('Tanggal Mulai: ${_formatDate(_startDate)}'),
                  Text(
                    'Tanggal Selesai: ${_isOngoing ? "-" : _formatDate(_endDate)}',
                  ),
                  Text('Status: ${_isOngoing ? "Masih Berjalan" : "Selesai"}'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );

      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401 || e.statusCode == 403) {
        await context.read<AuthState>().logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi berakhir. Silakan login kembali.'),
          ),
        );
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menambahkan pendidikan: HTTP ${e.statusCode}'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Add Education Form')),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Institution Name ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: "SMA 67 Jayakarta",
                    labelText: "Nama Institusi Pendidikan",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _institutionName = value ?? "";
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Nama institusi pendidikan tidak boleh kosong!";
                    }
                    return null;
                  },
                ),
              ),

              // === Description ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: "Deskripsi terkait jurusan, IPK, kegiatan, dll.",
                    labelText: "Deskripsi Pendidikan",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _description = value ?? "";
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Deskripsi pendidikan tidak boleh kosong!";
                    }
                    return null;
                  },
                ),
              ),

              // === Thumbnail URL (Opsional) ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: 'https://example.com/thumbnail.png (opsional)',
                    labelText: 'Thumbnail URL (Opsional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _thumbnail = value?.trim() ?? '';
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return null;
                    }
                    final uri = Uri.tryParse(value.trim());
                    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
                      return 'Masukkan URL yang valid (mis. https://...)';
                    }
                    return null;
                  },
                ),
              ),

              // === Start Date ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: FormField<DateTime>(
                  validator: (value) {
                    if (_startDate == null) {
                      return "Tanggal mulai tidak boleh kosong!";
                    }
                    return null;
                  },
                  builder: (FormFieldState<DateTime> state) {
                    return InkWell(
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: _startDate ?? DateTime.now(),
                          firstDate: DateTime(1950),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            _startDate = picked;
                            // Reset tanggal selesai jika lebih awal dari tanggal mulai baru
                            if (_endDate != null &&
                                _endDate!.isBefore(_startDate!)) {
                              _endDate = null;
                              _endDateFieldKey.currentState?.didChange(null);
                            }
                          });
                          state.didChange(picked);
                        }
                      },
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: "Tanggal Mulai",
                          suffixIcon: const Icon(Icons.calendar_today),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                          errorText: state.errorText,
                        ),
                        child: Text(
                          _startDate == null
                              ? "Pilih Tanggal Mulai"
                              : _formatDate(_startDate),
                          style: TextStyle(
                            color: _startDate == null
                                ? Colors.grey[600]
                                : Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // === Checkbox Masih Berjalan ===
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: Colors.indigo,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text("Pendidikan ini masih berjalan (Saat ini)"),
                  value: _isOngoing,
                  onChanged: (bool? value) {
                    setState(() {
                      _isOngoing = value ?? false;
                      if (_isOngoing) {
                        _endDate = null;
                        _endDateFieldKey.currentState?.reset();
                      }
                    });
                  },
                ),
              ),

              // === End Date ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: FormField<DateTime>(
                  key: _endDateFieldKey,
                  validator: (value) {
                    if (!_isOngoing && _endDate == null) {
                      return "Tanggal selesai wajib diisi jika sudah lulus/selesai!";
                    }
                    return null;
                  },
                  builder: (FormFieldState<DateTime> state) {
                    return InkWell(
                      onTap: _isOngoing
                          ? null
                          : () async {
                              final DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate:
                                    _endDate ?? _startDate ?? DateTime.now(),
                                firstDate: _startDate ?? DateTime(1950),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                setState(() {
                                  _endDate = picked;
                                });
                                state.didChange(picked);
                              }
                            },
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: "Tanggal Selesai",
                          suffixIcon: const Icon(Icons.calendar_today),
                          filled: _isOngoing,
                          fillColor: Colors.grey[200],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                          errorText: state.errorText,
                        ),
                        child: Text(
                          _isOngoing
                              ? "Sekarang (Masih Berjalan)"
                              : (_endDate == null
                                    ? "Pilih Tanggal Selesai"
                                    : _formatDate(_endDate)),
                          style: TextStyle(
                            color: _isOngoing || _endDate == null
                                ? Colors.grey[600]
                                : Colors.black,
                            fontStyle: _isOngoing
                                ? FontStyle.italic
                                : FontStyle.normal,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // === Tombol Reset dan Save ===
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.indigo,
                            side: const BorderSide(color: Colors.indigo),
                          ),
                          onPressed: _isSubmitting
                              ? null
                              : () {
                                  _formKey.currentState!.reset();
                                  _endDateFieldKey.currentState?.reset();
                                  setState(() {
                                    _institutionName = "";
                                    _description = "";
                                    _thumbnail = "";
                                    _startDate = null;
                                    _endDate = null;
                                    _isOngoing = false;
                                  });
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      const SnackBar(
                                        content: Text("Form telah dikosongkan"),
                                      ),
                                    );
                                },
                          child: const Text("Reset"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ButtonStyle(
                            backgroundColor: WidgetStateProperty.all(
                              Colors.indigo,
                            ),
                          ),
                          onPressed: _isSubmitting ? null : _submit,
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  "Save",
                                  style: TextStyle(color: Colors.white),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
