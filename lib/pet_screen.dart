import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pet_state.dart';

class PetScreen extends StatefulWidget {
  const PetScreen({super.key});

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) context.read<PetState>().tick();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _face(PetState pet) {
    if (pet.isHungry) return '😿';
    if (pet.isSad) return '🐱';
    return '😺';
  }

  String _status(PetState pet) {
    if (pet.isHungry) return 'Хочет есть';
    if (pet.isSad) return 'Скучает';
    return 'Всё хорошо';
  }

  @override
  Widget build(BuildContext context) {
    final pet = context.watch<PetState>();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Chip(
              avatar: const Icon(Icons.monetization_on, color: Colors.amber),
              label: Text('${pet.coins}'),
            ),
          ),
          const Spacer(),
          Text(_face(pet), style: const TextStyle(fontSize: 120)),
          const SizedBox(height: 12),
          Text(pet.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(_status(pet)),
          const SizedBox(height: 28),
          _StatBar(label: 'Сытость', value: pet.hunger, color: Colors.orange),
          const SizedBox(height: 14),
          _StatBar(label: 'Настроение', value: pet.mood, color: Colors.pink),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    final ok = pet.feed();
                    if (!ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Не хватает монет')),
                      );
                    }
                  },
                  icon: const Icon(Icons.restaurant),
                  label: Text('Покормить (${PetState.feedCost})'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: pet.play,
                  icon: const Icon(Icons.sports_esports),
                  label: Text('Играть (+${PetState.playReward})'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _StatBar({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.round()}%'),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value / 100,
            minHeight: 12,
            color: color,
          ),
        ),
      ],
    );
  }
}
