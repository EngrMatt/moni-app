import 'package:flutter/material.dart';

import '../../app/moni_controller.dart';
import '../../data/moni_api.dart';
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
  bool busy = false;
  String label = '';
  String icon = categoryIconChoices.first;

  @override
  void initState() {
    super.initState();
    AppScope.read(context).loadCategories();
  }

  void _closeForm() {
    setState(() {
      adding = false;
      label = '';
      icon = categoryIconChoices.first;
    });
  }

  Future<void> _delete(LedgerCategory category) async {
    final app = AppScope.read(context);
    final ok = await showMoniConfirm(
      context,
      title: '刪除「${category.name}」？',
      message: '之前用這個分類記的帳會保留，但之後記帳就選不到它了。',
      confirmLabel: '刪除',
    );
    if (!ok || !mounted) return;
    try {
      await app.deleteCategory(category.id);
    } on ApiException catch (e) {
      if (mounted) showMoniInfo(context, '沒有刪除成功', e.message);
    }
  }

  Future<void> _create() async {
    final app = AppScope.read(context);
    setState(() => busy = true);
    try {
      await app.addCategory(label.trim(), icon, type);
      if (!mounted) return;
      setState(() => busy = false);
      _closeForm();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => busy = false);
      showMoniInfo(context, '沒有新增成功', e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final shown = app.categoriesFor(type);
    return MoniPage(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: adding ? _addForm() : _list(shown),
      ),
    );
  }

  Widget _list(List<LedgerCategory> shown) {
    return ListView(
      children: [
        CloseBar(title: '分類管理', onClose: () => Navigator.pop(context)),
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
            '刪除分類不會影響已經記好的帳',
            style: TextStyle(fontSize: 11, color: MoniColors.muted, height: 1.6),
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
                    key: Key('manage-${category.id}'),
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
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            category.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: MoniColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        GestureDetector(
                          key: Key('delete-${category.id}'),
                          onTap: () => _delete(category),
                          behavior: HitTestBehavior.opaque,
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
          key: const Key('category-add'),
          label: '＋ 新增分類',
          onPressed: () => setState(() => adding = true),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _addForm() {
    return ListView(
      children: [
        CloseBar(title: '分類管理', onClose: () => Navigator.pop(context)),
        const SizedBox(height: 19),
        Text(
          type == TxType.expense ? '新增支出分類' : '新增收入分類',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: MoniColors.muted,
          ),
        ),
        const SizedBox(height: 14),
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
          key: const Key('category-name'),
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
                    color: icon == name ? MoniColors.yellowSoft : MoniColors.soft,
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
          key: const Key('category-create'),
          label: busy ? '新增中…' : '新增分類',
          onPressed: label.trim().isEmpty || busy ? null : _create,
        ),
        GestureDetector(
          onTap: busy ? null : _closeForm,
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
