import 'package:flutter/material.dart';

class SwipeToDeleteWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onDelete;
  final String confirmMessage;
  final Color backgroundColor;
  final IconData deleteIcon;

  const SwipeToDeleteWrapper({
    super.key,
    required this.child,
    required this.onDelete,
    this.confirmMessage = 'Are you sure you want to delete this item?',
    this.backgroundColor = Colors.red,
    this.deleteIcon = Icons.delete,
  });

  @override
  State<SwipeToDeleteWrapper> createState() => _SwipeToDeleteWrapperState();
}

class _SwipeToDeleteWrapperState extends State<SwipeToDeleteWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text(widget.confirmMessage),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _controller.reverse();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _animateDelete();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _animateDelete() async {
    setState(() => _isAnimating = true);
    await _controller.forward();
    widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          widget.deleteIcon,
          color: Colors.white,
          size: 28,
        ),
      ),
      confirmDismiss: (direction) async {
        _confirmDelete();
        return false; // Don't auto-dismiss, we handle it manually
      },
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Transform.scale(
            scale: _isAnimating ? 1.0 - _animation.value : 1.0,
            child: Opacity(
              opacity: _isAnimating ? 1.0 - _animation.value : 1.0,
              child: widget.child,
            ),
          );
        },
      ),
    );
  }
}

class SlideToRevealActions extends StatefulWidget {
  final Widget child;
  final List<SlideAction> actions;
  final double actionExtent;

  const SlideToRevealActions({
    super.key,
    required this.child,
    required this.actions,
    this.actionExtent = 80,
  });

  @override
  State<SlideToRevealActions> createState() => _SlideToRevealActionsState();
}

class _SlideToRevealActionsState extends State<SlideToRevealActions>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(-widget.actions.length * 0.2, 0),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        if (details.delta.dx < -10) {
          _controller.forward();
        } else if (details.delta.dx > 10) {
          _controller.reverse();
        }
      },
      child: Stack(
        children: [
          // Action buttons
          Positioned.fill(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: widget.actions.map((action) {
                return Container(
                  width: widget.actionExtent,
                  decoration: BoxDecoration(
                    color: action.backgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        _controller.reverse();
                        action.onPressed();
                      },
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              action.icon,
                              color: action.foregroundColor,
                              size: 24,
                            ),
                            if (action.label != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                action.label!,
                                style: TextStyle(
                                  color: action.foregroundColor,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          // Main content
          SlideTransition(
            position: _slideAnimation,
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

class SlideAction {
  final IconData icon;
  final String? label;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onPressed;

  const SlideAction({
    required this.icon,
    this.label,
    required this.backgroundColor,
    this.foregroundColor = Colors.white,
    required this.onPressed,
  });
}
