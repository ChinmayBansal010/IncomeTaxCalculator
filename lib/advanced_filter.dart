import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AdvancedFilterData {
  String designation;
  String empType;
  String group;
  String category;
  String place;
  String level;
  String mincrement;
  DateTime? retirementFrom;
  DateTime? retirementTo;

  AdvancedFilterData({
    this.designation = 'All',
    this.empType = 'All',
    this.group = 'All',
    this.category = 'All',
    this.place = 'All',
    this.level = 'All',
    this.mincrement = 'All',
    this.retirementFrom,
    this.retirementTo,
  });

  bool get isClear =>
      designation == 'All' &&
      empType == 'All' &&
      group == 'All' &&
      category == 'All' &&
      place == 'All' &&
      level == 'All' &&
      mincrement == 'All' &&
      retirementFrom == null &&
      retirementTo == null;

  int get activeCount {
    int count = 0;
    if (designation != 'All') count++;
    if (empType != 'All') count++;
    if (group != 'All') count++;
    if (category != 'All') count++;
    if (place != 'All') count++;
    if (level != 'All') count++;
    if (mincrement != 'All') count++;
    if (retirementFrom != null || retirementTo != null) count++;
    return count;
  }

  void reset() {
    designation = 'All';
    empType = 'All';
    group = 'All';
    category = 'All';
    place = 'All';
    level = 'All';
    mincrement = 'All';
    retirementFrom = null;
    retirementTo = null;
  }

  bool matches(Map<String, dynamic> details) {
    if (designation != 'All') {
      final val = details['designation']?.toString().trim().toLowerCase() ?? '';
      if (val != designation.trim().toLowerCase()) return false;
    }

    if (empType != 'All') {
      final val = details['emptype']?.toString().trim().toLowerCase() ?? '';
      if (val != empType.trim().toLowerCase()) return false;
    }

    if (group != 'All') {
      final val = details['group']?.toString().trim().toLowerCase() ?? '';
      if (val != group.trim().toLowerCase()) return false;
    }

    if (category != 'All') {
      final val = details['category']?.toString().trim().toLowerCase() ?? '';
      if (val != category.trim().toLowerCase()) return false;
    }

    if (place != 'All') {
      final val = details['place']?.toString().trim().toLowerCase() ?? '';
      if (val != place.trim().toLowerCase()) return false;
    }

    if (level != 'All') {
      final val = details['level']?.toString().trim().toLowerCase() ?? '';
      if (val != level.trim().toLowerCase()) return false;
    }

    if (mincrement != 'All') {
      final val = details['mincrement']?.toString().trim().toLowerCase() ?? '';
      final filterVal = mincrement.trim().toLowerCase();
      bool matched = val == filterVal ||
          (filterVal.startsWith('jan') && val.startsWith('jan')) ||
          (filterVal.startsWith('jul') && val.startsWith('jul'));
      if (!matched) return false;
    }

    if (retirementFrom != null || retirementTo != null) {
      final dortStr = details['dort']?.toString().trim() ?? '';
      if (dortStr.isEmpty) return false;
      final dt = parseDateHelper(dortStr);
      if (dt == null) return false;

      if (retirementFrom != null &&
          dt.isBefore(DateTime(retirementFrom!.year, retirementFrom!.month, retirementFrom!.day))) {
        return false;
      }
      if (retirementTo != null &&
          dt.isAfter(DateTime(retirementTo!.year, retirementTo!.month, retirementTo!.day, 23, 59, 59))) {
        return false;
      }
    }

    return true;
  }
}

DateTime? parseDateHelper(String input) {
  if (input.trim().isEmpty) return null;
  final str = input.trim();
  try {
    if (str.contains('/')) {
      final parts = str.split('/');
      if (parts.length == 3) {
        int d = int.parse(parts[0]);
        int m = int.parse(parts[1]);
        int y = int.parse(parts[2]);
        return DateTime(y, m, d);
      }
    } else if (str.contains('-')) {
      final parts = str.split('-');
      if (parts.length == 3) {
        if (parts[0].length == 4) {
          int y = int.parse(parts[0]);
          int m = int.parse(parts[1]);
          int d = int.parse(parts[2]);
          return DateTime(y, m, d);
        } else {
          int d = int.parse(parts[0]);
          int m = int.parse(parts[1]);
          int y = int.parse(parts[2]);
          return DateTime(y, m, d);
        }
      }
    }
  } catch (_) {}
  return null;
}

class AdvancedFilterWidget extends StatefulWidget {
  final AdvancedFilterData filterData;
  final Map<String, Map<String, dynamic>> records;
  final VoidCallback onFilterChanged;

  const AdvancedFilterWidget({
    super.key,
    required this.filterData,
    required this.records,
    required this.onFilterChanged,
  });

  @override
  State<AdvancedFilterWidget> createState() => _AdvancedFilterWidgetState();
}

class _AdvancedFilterWidgetState extends State<AdvancedFilterWidget> {
  bool _isExpanded = false;

  List<String> _getUniqueValues(String key) {
    final set = <String>{};
    for (final details in widget.records.values) {
      final val = details[key]?.toString().trim();
      if (val != null && val.isNotEmpty && val != 'null' && val != '0') {
        set.add(val);
      }
    }
    final list = set.toList()..sort();
    return ['All', ...list];
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    final activeCount = widget.filterData.activeCount;

    final designations = _getUniqueValues('designation');
    final empTypes = _getUniqueValues('emptype');
    final groups = _getUniqueValues('group');
    final categories = _getUniqueValues('category');
    final places = _getUniqueValues('place');
    final levels = _getUniqueValues('level');
    final mincrements = _getUniqueValues('mincrement');

    // Ensure currently selected value exists in options or default to 'All'
    if (!designations.contains(widget.filterData.designation)) widget.filterData.designation = 'All';
    if (!empTypes.contains(widget.filterData.empType)) widget.filterData.empType = 'All';
    if (!groups.contains(widget.filterData.group)) widget.filterData.group = 'All';
    if (!categories.contains(widget.filterData.category)) widget.filterData.category = 'All';
    if (!places.contains(widget.filterData.place)) widget.filterData.place = 'All';
    if (!levels.contains(widget.filterData.level)) widget.filterData.level = 'All';
    if (!mincrements.contains(widget.filterData.mincrement)) widget.filterData.mincrement = 'All';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20, vertical: 6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: activeCount > 0 ? const Color(0xFF3B82F6) : const Color(0xFFE2E8F0),
            width: activeCount > 0 ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: activeCount > 0
                  ? const Color(0xFF3B82F6).withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Filter Bar Header
            InkWell(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: activeCount > 0 ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.filter_list_rounded,
                        size: 18,
                        color: activeCount > 0 ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Advanced Filters',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (activeCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$activeCount Active',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    const Spacer(),
                    if (!widget.filterData.isClear)
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            widget.filterData.reset();
                          });
                          widget.onFilterChanged();
                        },
                        icon: const Icon(Icons.clear_all_rounded, size: 16, color: Color(0xFFDC2626)),
                        label: const Text(
                          'Clear Filters',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    Icon(
                      _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      color: const Color(0xFF64748B),
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),

            // Expanded Filter Options Panel
            if (_isExpanded) ...[
              const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final crossAxisCount = width < 600 ? 1 : (width < 900 ? 2 : 4);

                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _buildDropdownField(
                              label: 'Designation',
                              value: widget.filterData.designation,
                              items: designations,
                              onChanged: (val) {
                                setState(() => widget.filterData.designation = val!);
                                widget.onFilterChanged();
                              },
                              width: (width - (crossAxisCount - 1) * 12) / crossAxisCount,
                            ),
                            _buildDropdownField(
                              label: 'Employee Type',
                              value: widget.filterData.empType,
                              items: empTypes,
                              onChanged: (val) {
                                setState(() => widget.filterData.empType = val!);
                                widget.onFilterChanged();
                              },
                              width: (width - (crossAxisCount - 1) * 12) / crossAxisCount,
                            ),
                            _buildDropdownField(
                              label: 'Group',
                              value: widget.filterData.group,
                              items: groups,
                              onChanged: (val) {
                                setState(() => widget.filterData.group = val!);
                                widget.onFilterChanged();
                              },
                              width: (width - (crossAxisCount - 1) * 12) / crossAxisCount,
                            ),
                            _buildDropdownField(
                              label: 'Category',
                              value: widget.filterData.category,
                              items: categories,
                              onChanged: (val) {
                                setState(() => widget.filterData.category = val!);
                                widget.onFilterChanged();
                              },
                              width: (width - (crossAxisCount - 1) * 12) / crossAxisCount,
                            ),
                            _buildDropdownField(
                              label: 'Place of Duty',
                              value: widget.filterData.place,
                              items: places,
                              onChanged: (val) {
                                setState(() => widget.filterData.place = val!);
                                widget.onFilterChanged();
                              },
                              width: (width - (crossAxisCount - 1) * 12) / crossAxisCount,
                            ),
                            _buildDropdownField(
                              label: 'Pay Level',
                              value: widget.filterData.level,
                              items: levels,
                              onChanged: (val) {
                                setState(() => widget.filterData.level = val!);
                                widget.onFilterChanged();
                              },
                              width: (width - (crossAxisCount - 1) * 12) / crossAxisCount,
                            ),
                            _buildDropdownField(
                              label: 'Increment Month',
                              value: widget.filterData.mincrement,
                              items: mincrements,
                              onChanged: (val) {
                                setState(() => widget.filterData.mincrement = val!);
                                widget.onFilterChanged();
                              },
                              width: (width - (crossAxisCount - 1) * 12) / crossAxisCount,
                            ),
                            _buildRetirementDateFilter(
                              width: (width - (crossAxisCount - 1) * 12) / crossAxisCount,
                            ),
                          ],
                        );
                      },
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

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required double width,
  }) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: value != 'All' ? const Color(0xFF3B82F6) : const Color(0xFFCBD5E1),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: value != 'All' ? FontWeight.w800 : FontWeight.w600,
                  color: value != 'All' ? const Color(0xFF1D4ED8) : const Color(0xFF0F172A),
                ),
                items: items
                    .map((item) => DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        ))
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetirementDateFilter({required double width}) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy');

    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RETIREMENT DATE RANGE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: widget.filterData.retirementFrom ?? DateTime.now(),
                      firstDate: DateTime(1950),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        widget.filterData.retirementFrom = picked;
                      });
                      widget.onFilterChanged();
                    }
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: widget.filterData.retirementFrom != null
                            ? const Color(0xFF3B82F6)
                            : const Color(0xFFCBD5E1),
                      ),
                    ),
                    child: Text(
                      widget.filterData.retirementFrom != null
                          ? formatter.format(widget.filterData.retirementFrom!)
                          : 'From Date',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            widget.filterData.retirementFrom != null ? FontWeight.w800 : FontWeight.w500,
                        color: widget.filterData.retirementFrom != null
                            ? const Color(0xFF1D4ED8)
                            : const Color(0xFF64748B),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: widget.filterData.retirementTo ?? DateTime.now(),
                      firstDate: DateTime(1950),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        widget.filterData.retirementTo = picked;
                      });
                      widget.onFilterChanged();
                    }
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: widget.filterData.retirementTo != null
                            ? const Color(0xFF3B82F6)
                            : const Color(0xFFCBD5E1),
                      ),
                    ),
                    child: Text(
                      widget.filterData.retirementTo != null
                          ? formatter.format(widget.filterData.retirementTo!)
                          : 'To Date',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            widget.filterData.retirementTo != null ? FontWeight.w800 : FontWeight.w500,
                        color: widget.filterData.retirementTo != null
                            ? const Color(0xFF1D4ED8)
                            : const Color(0xFF64748B),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
