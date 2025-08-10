import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';
import '../widgets/app_layout.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/custom_cards.dart';
import '../providers/expense_provider.dart';
import '../models/transaction.dart';
import '../models/group.dart';
import '../theme/app_theme.dart';
import '../utils/error_handler.dart';
import '../utils/responsive_helper.dart';
import '../utils/app_utils.dart';
import '../utils/category_icons.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _categoryController = TextEditingController();
  late AnimationController _animationController;
  late AnimationController _submitController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _submitAnimation;
  
  TransactionType _selectedType = TransactionType.expense;
  String? _selectedGroupId;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _submitController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _slideAnimation = Tween<double>(
      begin: 50.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Interval(0.2, 1.0, curve: Curves.easeOut),
    ));

    _submitAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _submitController,
      curve: Curves.elasticIn,
    ));

    _animationController.forward();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ExpenseProvider>();
      if (provider.groups.isNotEmpty) {
        setState(() {
          _selectedGroupId = provider.groups.first.id;
        });
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _categoryController.dispose();
    _animationController.dispose();
    _submitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: 'Add Transaction',
      currentPath: '/add',
      child: Consumer<ExpenseProvider>(
        builder: (context, provider, child) {
          if (provider.groups.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('No groups available'),
                  SizedBox(height: 16),
                  Text('Please create a group first'),
                ],
              ),
            );
          }

          return AnimatedBuilder(
            animation: _fadeAnimation,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Transform.translate(
                  offset: Offset(0, _slideAnimation.value),
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Transaction Type Toggle
                          SlideInAnimation(
                            delay: 100,
                            child: _buildTypeToggle(),
                          ),
                          const SizedBox(height: 24),

                          // Amount Input
                          SlideInAnimation(
                            delay: 200,
                            child: _buildAmountInput(),
                          ),
                          const SizedBox(height: 16),

                          // Group Selection
                          SlideInAnimation(
                            delay: 300,
                            child: _buildGroupSelection(provider.groups),
                          ),
                          const SizedBox(height: 16),

                          // Category Input
                          SlideInAnimation(
                            delay: 400,
                            child: _buildCategoryInput(),
                          ),
                          const SizedBox(height: 16),

                          // Note Input
                          SlideInAnimation(
                            delay: 500,
                            child: _buildNoteInput(),
                          ),
                          const SizedBox(height: 16),

                          // Date Selection
                          SlideInAnimation(
                            delay: 600,
                            child: _buildDateSelection(),
                          ),
                          const SizedBox(height: 32),

                          // Submit Button
                          SlideInAnimation(
                            delay: 700,
                            child: _buildSubmitButton(provider),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTypeToggle() {
    return GradientCard(
      gradient: LinearGradient(
        colors: [
          AppTheme.primaryGradientStart.withOpacity(0.1),
          AppTheme.primaryGradientEnd.withOpacity(0.1),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Transaction Type',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildTypeOption(
                  TransactionType.income,
                  'Income',
                  AppTheme.incomeColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTypeOption(
                  TransactionType.expense,
                  'Expense',
                  AppTheme.expenseColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeOption(TransactionType type, String label, Color color) {
    final isSelected = _selectedType == type;
    
    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: GestureDetector(
        onTap: () => setState(() => _selectedType = type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.2) : Colors.transparent,
            border: Border.all(
              color: isSelected ? color : Theme.of(context).dividerColor,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected ? [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ] : null,
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  type == TransactionType.income 
                    ? Icons.trending_up 
                    : Icons.trending_down,
                  color: isSelected ? color : Theme.of(context).textTheme.bodyMedium?.color,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: isSelected ? color : null,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountInput() {
    return NeumorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Amount',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          TextFormField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: _selectedType == TransactionType.income 
                ? AppTheme.incomeColor 
                : AppTheme.expenseColor,
            ),
            decoration: InputDecoration(
              hintText: '0.00',
              prefixIcon: Icon(
                Icons.attach_money,
                color: _selectedType == TransactionType.income 
                  ? AppTheme.incomeColor 
                  : AppTheme.expenseColor,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface.withOpacity(0.5),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _selectedType == TransactionType.income 
                    ? AppTheme.incomeColor 
                    : AppTheme.expenseColor,
                  width: 2,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter an amount';
              }
              final amount = double.tryParse(value);
              if (amount == null || amount <= 0) {
                return 'Please enter a valid amount';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGroupSelection(List<Group> groups) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Group',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedGroupId,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface.withOpacity(0.5),
              prefixIcon: Icon(Icons.group),
            ),
            items: groups.map((group) {
              return DropdownMenuItem(
                value: group.id,
                child: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: group.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(group.name),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) => setState(() => _selectedGroupId = value),
            validator: (value) => value == null ? 'Please select a group' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryInput() {
    final suggestions = CategoryIcons.getSuggestedCategories(_selectedType == TransactionType.income);
    
    return NeumorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Category',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          TextFormField(
            controller: _categoryController,
            decoration: InputDecoration(
              hintText: 'Enter category (optional)',
              prefixIcon: Icon(
                CategoryIcons.getIcon(_categoryController.text),
                color: CategoryIcons.getCategoryColor(_categoryController.text, _selectedType == TransactionType.income),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface.withOpacity(0.5),
            ),
            onChanged: (value) {
              setState(() {}); // Rebuild to update icon
            },
          ),
          const SizedBox(height: 12),
          Text(
            'Suggested Categories:',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions.map((category) {
              return InkWell(
                onTap: () {
                  _categoryController.text = category;
                  setState(() {});
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: CategoryIcons.getCategoryColor(category, _selectedType == TransactionType.income).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: CategoryIcons.getCategoryColor(category, _selectedType == TransactionType.income).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CategoryIcons.getIcon(category),
                        size: 16,
                        color: CategoryIcons.getCategoryColor(category, _selectedType == TransactionType.income),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: 12,
                          color: CategoryIcons.getCategoryColor(category, _selectedType == TransactionType.income),
                          fontWeight: FontWeight.w500,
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
    );
  }

  Widget _buildNoteInput() {
    return NeumorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Note',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          TextFormField(
            controller: _noteController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Add a note (optional)',
              prefixIcon: Padding(
                padding: EdgeInsets.only(bottom: 40),
                child: Icon(Icons.note_add),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface.withOpacity(0.5),
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Date',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          InkWell(
            onTap: _selectDate,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: ResponsiveHelper.getResponsivePadding(context).copyWith(top: 16, bottom: 16),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).dividerColor,
                ),
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    color: AppTheme.balanceColor,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppUtils.formatFullDate(_selectedDate),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: Theme.of(context).hintColor,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(ExpenseProvider provider) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: _selectedType == TransactionType.income
            ? AppTheme.incomeGradient
            : AppTheme.expenseGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (_selectedType == TransactionType.income
                ? AppTheme.incomeColor
                : AppTheme.expenseColor).withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: AnimatedBuilder(
        animation: _submitAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _submitAnimation.value,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () => _submitTransaction(provider),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isLoading
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _selectedType == TransactionType.income
                              ? Icons.add_circle
                              : Icons.remove_circle,
                          color: Colors.white,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Add ${_selectedType.name.toUpperCase()}',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitTransaction(ExpenseProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    // Validate group selection
    if (_selectedGroupId == null) {
      handleError(
        'Please select a group for this transaction',
        errorType: ErrorType.validation,
        showSnackBar: true,
        showDialog: false,
      );
      return;
    }

    setState(() => _isLoading = true);
    
    // Start submit animation
    _submitController.forward();

    try {
      // Additional validation
      final amountText = _amountController.text.trim();
      if (amountText.isEmpty) {
        throw Exception('Amount is required');
      }

      final amount = double.tryParse(amountText);
      if (amount == null || amount <= 0) {
        throw Exception('Please enter a valid amount greater than 0');
      }

      if (amount > 1000000) {
        throw Exception('Amount cannot exceed \$1,000,000');
      }

      final transaction = Transaction(
        id: const Uuid().v4(),
        amount: amount,
        note: _noteController.text.isNotEmpty 
            ? _noteController.text.trim()
            : null,
        type: _selectedType,
        category: _categoryController.text.isNotEmpty
            ? _categoryController.text.trim()
            : null,
        groupId: _selectedGroupId!,
        date: _selectedDate,
        createdAt: DateTime.now(),
      );

      await provider.addTransaction(transaction);
      
      // Show success animation then navigate
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (mounted) {
        showSuccess('Transaction added successfully!');
        context.go('/');
      }
    } catch (e) {
      _submitController.reset();
      
      if (mounted) {
        if (e.toString().contains('Exception:')) {
          // These are our custom validation errors
          handleError(
            e.toString().replaceAll('Exception: ', ''),
            errorType: ErrorType.validation,
            showSnackBar: true,
            showDialog: false,
          );
        } else if (provider.lastError != null) {
          // Error from provider
          handleError(
            provider.lastError!,
            showDialog: true,
          );
        } else {
          // Unknown error
          handleError(
            e,
            customMessage: 'Failed to add transaction. Please try again.',
            errorType: ErrorType.general,
            showDialog: true,
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
