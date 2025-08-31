import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../widgets/app_layout.dart';
import '../widgets/custom_cards.dart';
import '../providers/group_provider.dart';
import '../models/expense_group.dart';
import '../services/smart_suggestions_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';

class GroupAddExpenseScreen extends StatefulWidget {
  final String groupId;

  const GroupAddExpenseScreen({
    super.key,
    required this.groupId,
  });

  @override
  State<GroupAddExpenseScreen> createState() => _GroupAddExpenseScreenState();
}

class _GroupAddExpenseScreenState extends State<GroupAddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _smartSuggestionsService = SmartSuggestionsService();

  ExpenseType _selectedType = ExpenseType.shared;
  String _selectedCategory = 'Food';
  DateTime _selectedDate = DateTime.now();
  List<String> _selectedUserIds = [];
  bool _showSmartSuggestions = true;
  List<String> _titleSuggestions = [];
  List<String> _descriptionSuggestions = [];
  AmountRange? _smartAmountRange;

  final List<String> _categories = [
    'Food', 'Transportation', 'Entertainment', 'Shopping',
    'Utilities', 'Healthcare', 'Travel', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final groupProvider = context.read<GroupProvider>();
      groupProvider.selectGroup(widget.groupId);
      _loadSmartSuggestions();
    });
    
    _titleController.addListener(_onTitleChanged);
    _setupSmartDefaults();
  }

  void _loadSmartSuggestions() async {
    final titleSuggestions = await _smartSuggestionsService.getSmartTitleSuggestions(_selectedCategory, '');
    final descriptionSuggestions = _smartSuggestionsService.getPopularDescriptions(_selectedCategory);
    final smartAmountRange = _smartSuggestionsService.getAmountRange(_selectedCategory);
    
    setState(() {
      _titleSuggestions = titleSuggestions;
      _descriptionSuggestions = descriptionSuggestions;
      _smartAmountRange = smartAmountRange;
    });
  }

  void _onTitleChanged() async {
    final text = _titleController.text;
    if (text.isNotEmpty) {
      final titleSuggestions = await _smartSuggestionsService.getSmartTitleSuggestions(_selectedCategory, text);
      final selectedType = _smartSuggestionsService.getSuggestedType(_selectedCategory, text);
      
      setState(() {
        _titleSuggestions = titleSuggestions;
        _selectedType = selectedType;
      });
    }
  }

  void _setupSmartDefaults() {
    // Set smart default amount based on category and group size
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final groupProvider = context.read<GroupProvider>();
      final group = groupProvider.selectedGroup;
      if (group != null) {
        final suggestedAmount = _smartSuggestionsService.getSuggestedAmount(_selectedCategory, group.members.length);
        _amountController.text = suggestedAmount.toStringAsFixed(2);
      }
    });
  }

  void _onCategoryChanged(String newCategory) {
    setState(() {
      _selectedCategory = newCategory;
    });
    _loadSmartSuggestions();
    _setupSmartDefaults();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GroupProvider>(
      builder: (context, groupProvider, child) {
        final group = groupProvider.selectedGroup;
        
        if (group == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return AppLayout(
          title: 'Add Expense',
          currentPath: '/group-add-expense',
          showBackButton: true,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildGroupHeader(group),
                const SizedBox(height: 24),
                _buildExpenseTypeSelector(),
                const SizedBox(height: 20),
                _buildTitleField(),
                const SizedBox(height: 16),
                _buildAmountField(),
                const SizedBox(height: 16),
                _buildCategorySelector(),
                const SizedBox(height: 16),
                _buildDescriptionField(),
                const SizedBox(height: 16),
                _buildDateSelector(),
                const SizedBox(height: 20),
                if (_selectedType == ExpenseType.specific) ...[
                  _buildMemberSelector(group),
                  const SizedBox(height: 20),
                ],
                _buildSubmitButton(groupProvider),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGroupHeader(ExpenseGroup group) {
    return NeumorphicCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Color(int.parse(group.color.replaceFirst('#', '0xFF'))),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                LucideIcons.users,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${group.members.length} members',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpenseTypeSelector() {
    return NeumorphicCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Expense Type',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildTypeOption(
                    ExpenseType.shared,
                    'Shared',
                    'Split equally among all members',
                    LucideIcons.users,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTypeOption(
                    ExpenseType.specific,
                    'Specific',
                    'Split among selected members',
                    LucideIcons.userCheck,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildTypeOption(
              ExpenseType.personal,
              'Personal',
              'Only for you (not shared)',
              LucideIcons.user,
              isFullWidth: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeOption(
    ExpenseType type,
    String title,
    String description,
    IconData icon, {
    bool isFullWidth = false,
  }) {
    final isSelected = _selectedType == type;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        width: isFullWidth ? double.infinity : null,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected 
            ? AppTheme.primaryGradientStart.withOpacity(0.1)
            : Colors.transparent,
          border: Border.all(
            color: isSelected 
              ? AppTheme.primaryGradientStart
              : Theme.of(context).colorScheme.outline.withOpacity(0.3),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected 
                    ? AppTheme.primaryGradientStart
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isSelected 
                      ? AppTheme.primaryGradientStart
                      : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return NeumorphicCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Expense Title',
                hintText: 'e.g., Dinner at restaurant',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                suffixIcon: Icon(LucideIcons.lightbulb, size: 16),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an expense title';
                }
                return null;
              },
            ),
            if (_showSmartSuggestions && _titleSuggestions.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Smart Suggestions:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _titleSuggestions.take(5).map((suggestion) {
                  return ActionChip(
                    label: Text(
                      suggestion,
                      style: const TextStyle(fontSize: 11),
                    ),
                    onPressed: () async {
                      _titleController.text = suggestion;
                      _onTitleChanged();
                      
                      // Auto-fill description if available
                      final templates = await _smartSuggestionsService.getTemplatesForCategory(_selectedCategory);
                      final template = templates.firstWhere(
                        (t) => t.title == suggestion,
                        orElse: () => templates.first,
                      );
                      _descriptionController.text = template.description;
                    },
                    backgroundColor: AppTheme.primaryGradientStart.withOpacity(0.1),
                    labelStyle: TextStyle(color: AppTheme.primaryGradientStart),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAmountField() {
    return NeumorphicCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount',
                hintText: '0.00',
                prefixText: '₹ ',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                suffixIcon: Icon(LucideIcons.dollarSign, size: 16),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an amount';
                }
                final amount = double.tryParse(value);
                if (amount == null || amount <= 0) {
                  return 'Please enter a valid amount';
                }
                return null;
              },
            ),
            if (_showSmartSuggestions && _smartAmountRange != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGradientStart.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.primaryGradientStart.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.lightbulb,
                      size: 14,
                      color: AppTheme.primaryGradientStart,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Typical range: ₹${_smartAmountRange!.min.toStringAsFixed(0)} - ₹${_smartAmountRange!.max.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.primaryGradientStart,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        _amountController.text = _smartAmountRange!.suggested.toStringAsFixed(0);
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: const Size(0, 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Use ₹${_smartAmountRange!.suggested.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return NeumorphicCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Category',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((category) {
                final isSelected = _selectedCategory == category;
                
                return InkWell(
                  onTap: () {
                    _onCategoryChanged(category);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected 
                        ? AppTheme.primaryGradientStart 
                        : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected 
                          ? AppTheme.primaryGradientStart 
                          : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.lightbulb,
                          size: 14,
                          color: isSelected ? Colors.white : AppTheme.primaryGradientStart,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          category,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionField() {
    return NeumorphicCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TextFormField(
          controller: _descriptionController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Description (Optional)',
            hintText: 'Add more details about this expense...',
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    return NeumorphicCard(
      child: ListTile(
        leading: const Icon(LucideIcons.calendar),
        title: const Text('Date'),
        subtitle: Text(AppUtils.formatFullDate(_selectedDate)),
        trailing: const Icon(LucideIcons.chevronRight),
        onTap: () async {
          final date = await showDatePicker(
            context: context,
            initialDate: _selectedDate,
            firstDate: DateTime(2020),
            lastDate: DateTime.now(),
          );
          if (date != null) {
            setState(() => _selectedDate = date);
          }
        },
      ),
    );
  }

  Widget _buildMemberSelector(ExpenseGroup group) {
    return NeumorphicCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Members',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...group.members.map((member) {
              final isSelected = _selectedUserIds.contains(member.userId);
              return CheckboxListTile(
                title: Text(member.name),
                subtitle: Text(member.email),
                value: isSelected,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _selectedUserIds.add(member.userId);
                    } else {
                      _selectedUserIds.remove(member.userId);
                    }
                  });
                },
              );
            }).toList(),
            if (_selectedUserIds.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Please select at least one member',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton(GroupProvider groupProvider) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: groupProvider.isLoading ? null : _submitExpense,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: groupProvider.isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text(
                'Add Expense',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  void _submitExpense() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate specific members selection
    if (_selectedType == ExpenseType.specific && _selectedUserIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one member for specific expense'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final groupProvider = context.read<GroupProvider>();
    final amount = double.parse(_amountController.text);

    await groupProvider.addExpense(
      groupId: widget.groupId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty 
        ? null 
        : _descriptionController.text.trim(),
      amount: amount,
      category: _selectedCategory,
      type: _selectedType,
      specificUserIds: _selectedType == ExpenseType.specific 
        ? _selectedUserIds 
        : null,
      date: _selectedDate,
    );

    if (mounted) {
      if (groupProvider.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(groupProvider.errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Expense added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }
}
