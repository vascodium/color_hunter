import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_top_bar.dart';
import 'color_list_viewmodel.dart';
import '../../core/widgets/color_card_widget.dart';

/// Page that lists every color the player has discovered or still needs to find.
class ColorListPage extends StatelessWidget {
  const ColorListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ColorListViewModel>();
    final colors = viewModel.colors;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const AppTopBar(
        title: AppStrings.listTitle,
        helpText: AppStrings.listHelpText,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: colors.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: colors.length,
                  itemBuilder: (context, index) {
                    final colorItem = colors[index];
                    return ColorCardWidget(
                      item: colorItem,
                      initiallyExpanded: index == 0 && colorItem.unlocked,
                    );
                  },
                ),
        ),
      ),
    );
  }
}
