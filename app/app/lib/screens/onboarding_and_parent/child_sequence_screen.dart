import 'package:flutter/material.dart';
import '../../models/app_flow_state.dart';

class ChildSequenceScreen extends StatefulWidget {
  final AppFlowState flowState;
  const ChildSequenceScreen({super.key, required this.flowState});

  @override
  State<ChildSequenceScreen> createState() => _ChildSequenceScreenState();
}

class _ChildSequenceScreenState extends State<ChildSequenceScreen> {
  @override
  Widget build(BuildContext context) {
    final items = widget.flowState.childOrder;
    return Scaffold(
      appBar: AppBar(title: const Text('Gyermek sorrendisége')),
      body: ReorderableListView.builder(
        itemCount: items.length,
        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (newIndex > oldIndex) newIndex -= 1;
            final item = items.removeAt(oldIndex);
            items.insert(newIndex, item);
          });
        },
        itemBuilder: (context, index) {
          return ListTile(
            key: ValueKey(items[index]),
            leading: CircleAvatar(child: Text('${index + 1}')),
            title: Text(items[index]),
            trailing: const Icon(Icons.drag_handle),
          );
        },
      ),
    );
  }
}