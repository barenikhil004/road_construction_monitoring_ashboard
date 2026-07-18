import 'package:flutter/material.dart';
import '../../../data/models/project_model.dart';

class ProjectsFilterProvider extends ChangeNotifier {
  String _searchQuery = '';
  String _selectedDistrict = 'All';
  String _selectedAuthority = 'All';
  String _selectedStatus = 'All'; // "All" or a ProjectStatus enum name
  String _sortBy = 'name'; // "name", "completion", "budget", "date"
  bool _sortAscending = true;

  String get searchQuery => _searchQuery;
  String get selectedDistrict => _selectedDistrict;
  String get selectedAuthority => _selectedAuthority;
  String get selectedStatus => _selectedStatus;
  String get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedDistrict(String district) {
    _selectedDistrict = district;
    notifyListeners();
  }

  void setSelectedAuthority(String authority) {
    _selectedAuthority = authority;
    notifyListeners();
  }

  void setSelectedStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setSortBy(String sortBy) {
    if (_sortBy == sortBy) {
      _sortAscending = !_sortAscending;
    } else {
      _sortBy = sortBy;
      _sortAscending = true;
    }
    notifyListeners();
  }

  void reset() {
    _searchQuery = '';
    _selectedDistrict = 'All';
    _selectedAuthority = 'All';
    _selectedStatus = 'All';
    _sortBy = 'name';
    _sortAscending = true;
    notifyListeners();
  }

  List<ProjectModel> getFilteredProjects(List<ProjectModel> projects) {
    var list = projects.where((project) {
      final matchesQuery = project.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          project.contractor.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          project.district.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          project.id.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesDistrict = _selectedDistrict == 'All' ||
          project.district == _selectedDistrict;

      final matchesAuthority = _selectedAuthority == 'All' ||
          project.authority == _selectedAuthority;

      final matchesStatus = _selectedStatus == 'All' ||
          project.status.name == _selectedStatus;

      return matchesQuery && matchesDistrict && matchesAuthority && matchesStatus;
    }).toList();

    list.sort((a, b) {
      int comparison;
      switch (_sortBy) {
        case 'completion':
          comparison = a.completionPercentage.compareTo(b.completionPercentage);
          break;
        case 'budget':
          comparison = a.budget.compareTo(b.budget);
          break;
        case 'date':
          comparison = a.startDate.compareTo(b.startDate);
          break;
        case 'name':
        default:
          comparison = a.name.compareTo(b.name);
      }
      return _sortAscending ? comparison : -comparison;
    });

    return list;
  }

  List<String> getUniqueDistricts(List<ProjectModel> projects) {
    final districts = projects.map((p) => p.district).toSet().toList()..sort();
    return ['All', ...districts];
  }

  List<String> getUniqueAuthorities(List<ProjectModel> projects) {
    final authorities = projects.map((p) => p.authority).toSet().toList()..sort();
    return ['All', ...authorities];
  }
}
