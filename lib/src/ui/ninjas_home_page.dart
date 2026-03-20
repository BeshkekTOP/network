import 'package:flutter/material.dart';

import '../models/dog_breed.dart';
import '../services/ninjas_service.dart';

enum NinjasMode { facts, dogs }

class NinjasHomePage extends StatefulWidget {
  const NinjasHomePage({
    super.key,
    required this.tokenController,
    required this.token,
    required this.service,
  });

  final TextEditingController tokenController;
  final ValueNotifier<String?> token;
  final NinjasService service;

  @override
  State<NinjasHomePage> createState() => _NinjasHomePageState();
}

class _NinjasHomePageState extends State<NinjasHomePage> {
  NinjasMode _mode = NinjasMode.facts;

  final TextEditingController _dogNameController = TextEditingController();
  int _factsLimit = 1;

  bool _isLoading = false;
  String? _error;

  List<String> _facts = const [];
  List<DogBreed> _dogs = const [];

  Future<void> _submit() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _facts = const [];
      _dogs = const [];
    });

    final token = widget.token.value;
    if (token == null || token.isEmpty) {
      setState(() {
        _isLoading = false;
        _error = 'Введите API-ключ в поле сверху (header: X-Api-Key).';
      });
      return;
    }

    if (_mode == NinjasMode.dogs &&
        _dogNameController.text.trim().isEmpty) {
      setState(() {
        _isLoading = false;
        _error = 'Введите имя породы (например: husky, golden retriever).';
      });
      return;
    }

    try {
      if (_mode == NinjasMode.facts) {
        final facts = await widget.service.fetchFacts(limit: _factsLimit);
        setState(() {
          _facts = facts;
          _isLoading = false;
        });
      } else {
        final dogs = await widget.service.searchDogs(
          name: _dogNameController.text,
        );
        setState(() {
          _dogs = dogs;
          _isLoading = false;
        });
      }
    } on NinjasApiException catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.message;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Unexpected error: $e';
      });
    }
  }

  @override
  void dispose() {
    _dogNameController.dispose();
    super.dispose();
  }

  Widget _buildFactsControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const Text('Количество фактов (limit):'),
        Slider(
          value: _factsLimit.toDouble(),
          min: 1,
          max: 10,
          divisions: 9,
          label: '$_factsLimit',
          onChanged: (v) {
            setState(() => _factsLimit = v.round());
          },
        ),
        Text(
          'Лимит влияет на запрос к `GET /v1/facts?limit=...`.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildDogsControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const Text('Имя породы (напр. husky, golden retriever):'),
        TextField(
          controller: _dogNameController,
          decoration: const InputDecoration(
            hintText: 'Введите имя породы...',
            border: OutlineInputBorder(),
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _submit(),
        ),
        Text(
          'Запрос уходит на `GET /v1/dogs?name=...`.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          _error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );
    }

    if (_mode == NinjasMode.facts) {
      if (_facts.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(12),
          child: Text('Нет данных. Нажмите “Запросить”.'),
        );
      }

      return ListView.separated(
        itemCount: _facts.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final fact = _facts[index];
          return ListTile(
            title: Text(
              fact,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          );
        },
      );
    }

    // Dogs mode
    if (_dogs.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text('Нет данных. Нажмите “Запросить”.'),
      );
    }

    return ListView.separated(
      itemCount: _dogs.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final dog = _dogs[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    dog.imageLink,
                    width: 92,
                    height: 92,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 92,
                      height: 92,
                      color: Colors.grey.shade200,
                      alignment: Alignment.center,
                      child: const Icon(Icons.pets),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dog.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _chip('Дружелюбие к детям: ${dog.goodWithChildren}/5'),
                          _chip('Дружелюбие к чужим: ${dog.goodWithStrangers}/5'),
                          _chip('Склонность к линьке: ${dog.shedding}/5'),
                          _chip('Уровень энергии: ${dog.energy}/5'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        [
                          if (dog.minLifeExpectancy != null &&
                              dog.maxLifeExpectancy != null)
                            'Срок жизни: ${dog.minLifeExpectancy}-${dog.maxLifeExpectancy} лет',
                          if (dog.minWeightMale != null &&
                              dog.maxWeightMale != null)
                            'Вес (кобели): ${dog.minWeightMale}-${dog.maxWeightMale} lb',
                        ].whereType<String>().join('\n'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _chip(String text) {
    return Chip(
      label: Text(text),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Ninjas (Dio + Interceptors)'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('API-ключ (X-Api-Key):'),
                  TextField(
                    controller: widget.tokenController,
                    decoration: const InputDecoration(
                      hintText: 'Введите ваш X-Api-Key...',
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                    onChanged: (v) => widget.token.value = v.trim(),
                  ),
                  const SizedBox(height: 12),
                  InputDecorator(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Что запрашиваем?',
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<NinjasMode>(
                        value: _mode,
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(
                            value: NinjasMode.facts,
                            child: Text('/v1/facts'),
                          ),
                          DropdownMenuItem(
                            value: NinjasMode.dogs,
                            child: Text('/v1/dogs'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() {
                            _mode = v;
                            _facts = const [];
                            _dogs = const [];
                            _error = null;
                          });
                        },
                      ),
                    ),
                  ),
                  if (_mode == NinjasMode.facts) _buildFactsControls(),
                  if (_mode == NinjasMode.dogs) _buildDogsControls(),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: const Text('Запросить'),
                ),
              ),
            ),

            const Divider(height: 1),
            Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }
}

