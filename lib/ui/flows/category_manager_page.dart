import 'package:flutter/material.dart';

import '../../app/moni_controller.dart';
import '../../data/catalog.dart';
import '../../domain/models.dart';
import '../../theme/moni_theme.dart';
import '../widgets.dart';

class CategoryManagerPage extends StatefulWidget {
  const CategoryManagerPage({super.key});

  @override
  State<CategoryManagerPage> createState() => _CategoryManagerPageState();
}

class _CategoryManagerPageState extends State<CategoryManagerPage> {
  TxType type = TxType.expense;
  bool adding = false;
  String label = '';
  String icon = categoryIconChoices.first;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final shown = app.categories.where((item) => item.type == type).toList();
    return MoniPage(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: adding ? _addForm(app) : _list(app, shown),
      ),
    );
  }

  void _rejectLocked(LedgerCategory category) {
    showMoniInfo(
      context,
      '此分類已鎖定',
      '「${category.label}」已被 ${category.usageCount} 筆帳目使用，為保留歷史帳目，不能刪除。',
    );
  }

  Widget _list(MoniController app, List<LedgerCategory> shown) {
    return ListView(
      children: [
        CloseBar(
          title: '分類管理',
          onClose: () => Navigator.pop(context),
          trailing: GestureDetector(
            onTap: app.restoreDefaultCategories,
            child: const Text(
              '恢復預設',
              style: TextStyle(
                fontSize: 11,
                color: MoniColors.blue,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        MoniSegment(
          labels: const ['支出', '收入'],
          index: type == TxType.expense ? 0 : 1,
          onChanged: (index) => setState(
            () => type = index == 0 ? TxType.expense : TxType.income,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 17),
          child: Text(
            '已有帳目使用的分類會鎖定刪除',
            style: TextStyle(
              fontSize: 11,
              color: MoniColors.muted,
              height: 1.6,
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 20) / 3;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final category in shown)
                  Container(
                    width: width,
                    height: 103,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: MoniColors.line),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: MoniColors.soft,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            moniIcon(category.icon),
                            size: 22,
                            color: MoniColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          category.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: MoniColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (category.usageCount > 0)
                          GestureDetector(
                            onTap: () => _rejectLocked(category),
                            child: const Icon(
                              Icons.lock_outline,
                              size: 14,
                              color: MoniColors.faint,
                            ),
                          )
                        else
                          GestureDetector(
                            onTap: () => app.deleteCategory(category.id),
                            child: const Icon(
                              Icons.remove_circle,
                              size: 17,
                              color: MoniColors.danger,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 23),
        MoniPrimaryButton(
          label: '＋ 新增分類',
          onPressed: () => setState(() => adding = true),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _addForm(MoniController app) {
    return ListView(
      children: [
        CloseBar(title: '分類管理', onClose: () => Navigator.pop(context)),
        const SizedBox(height: 19),
        const Text(
          '分類名稱',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: MoniColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          maxLength: 20,
          onChanged: (value) => setState(() => label = value),
          style: const TextStyle(fontSize: 13, color: MoniColors.ink),
          decoration: InputDecoration(
            counterText: '',
            hintText: '例如：點心',
            hintStyle: const TextStyle(color: MoniColors.faint),
            contentPadding: const EdgeInsets.symmetric(horizontal: 13),
            constraints: const BoxConstraints(minHeight: 48),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: MoniColors.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: MoniColors.ink),
            ),
          ),
        ),
        const SizedBox(height: 19),
        const Text(
          '選擇圖示',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: MoniColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (final name in categoryIconChoices)
              GestureDetector(
                onTap: () => setState(() => icon = name),
                child: Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: icon == name
                        ? MoniColors.yellowSoft
                        : MoniColors.soft,
                    borderRadius: BorderRadius.circular(14),
                    border: icon == name
                        ? Border.all(color: MoniColors.yellow)
                        : null,
                  ),
                  child: Icon(moniIcon(name), size: 23, color: MoniColors.ink),
                ),
              ),
          ],
        ),
        const SizedBox(height: 23),
        MoniPrimaryButton(
          label: '新增分類',
          onPressed: label.trim().isEmpty
              ? null
              : () {
                  app.addCategory(label.trim(), icon, type);
                  setState(() {
                    adding = false;
                    label = '';
                    icon = categoryIconChoices.first;
                  });
                },
        ),
        GestureDetector(
          onTap: () => setState(() {
            adding = false;
            label = '';
            icon = categoryIconChoices.first;
          }),
          child: const SizedBox(
            height: 44,
            child: Center(
              child: Text(
                '取消',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: MoniColors.muted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
