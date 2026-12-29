import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/category.dart';
import '../../../routes/app_pages.dart';
import '../../favorites/views/favorites_view.dart';
import '../controllers/home_controller.dart';
import '../widgets/category_card.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = [_buildCategoriesGrid(), const FavoritesView()];

    // Wrapping the Scaffold itself in Obx means it rebuilds whenever
    // isOnline or tabIndex change — both live on HomeController now.
    return Obx(() {
      final isOnline = controller.isOnline.value;
      final tabIndex = controller.tabIndex.value;
      return Scaffold(
        appBar: tabIndex == 0
            ? AppBar(
                title: const Text('IPTV Stream'),
                bottom: isOnline
                    ? null
                    : PreferredSize(
                        preferredSize: const Size.fromHeight(28),
                        child: Container(
                          color: Colors.orange.shade700,
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: const Text(
                            'Offline — showing cached channels where available',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
              )
            : null,
        body: IndexedStack(index: tabIndex, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tabIndex,
          onDestinationSelected: controller.changeTab,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.grid_view), label: 'Categories'),
            NavigationDestination(icon: Icon(Icons.favorite), label: 'Favorites'),
          ],
        ),
      );
    });
  }

  Widget _buildCategoriesGrid() {
    return SafeArea(
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.1,
        ),
        itemCount: kCategories.length,
        itemBuilder: (context, index) {
          final category = kCategories[index];
          return CategoryCard(
            category: category,
            onTap: () => Get.toNamed(Routes.CHANNEL, arguments: category),
          );
        },
      ),
    );
  }
}
