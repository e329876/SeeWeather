import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:seeweather_flutter/data/city_repository.dart';
import 'package:seeweather_flutter/models/city.dart';

class CityPage extends StatefulWidget {
  const CityPage({super.key, this.repository});

  final CityRepository? repository;

  @override
  State<CityPage> createState() => _CityPageState();
}

class _CityPageState extends State<CityPage> {
  late final Future<List<Province>> _provinces;
  Province? _selected;

  @override
  void initState() {
    super.initState();
    _provinces = (widget.repository ?? context.read<CityRepository>()).load();
  }

  void _goBack() {
    if (_selected != null) {
      setState(() => _selected = null);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _selected == null,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop && _selected != null) setState(() => _selected = null);
    },
    child: Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: _goBack),
        title: Text(_selected?.name ?? '选择省份'),
      ),
      body: FutureBuilder<List<Province>>(
        future: _provinces,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('城市数据加载失败'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final selected = _selected;
          if (selected != null) {
            return ListView.builder(
              itemCount: selected.cities.length,
              itemBuilder: (context, index) {
                final city = selected.cities[index];
                return ListTile(
                  leading: const Icon(Icons.location_city),
                  title: Text(city.name),
                  onTap: () => Navigator.of(context).pop(city.name),
                );
              },
            );
          }
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final province = snapshot.data![index];
              return ListTile(
                title: Text(province.name),
                subtitle: Text('${province.cities.length} 个城市'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => setState(() => _selected = province),
              );
            },
          );
        },
      ),
    ),
  );
}
