import '../../models/enums.dart';
import '../../models/work_item.dart';

class HierarchyUtils {
  static int computeSubtreeProgress(
    String itemId,
    List<WorkItem> allProjectItems,
  ) {
    final children = allProjectItems
        .where((i) => i.isStory && i.parentId == itemId)
        .toList();
    if (children.isEmpty) {
      for (final item in allProjectItems) {
        if (item.id == itemId) {
          return item.status == IssueStatus.done ? 100 : 0;
        }
      }
      return 0;
    }

    final doneCount = children
        .where((c) => c.status == IssueStatus.done)
        .length;
    return ((doneCount / children.length) * 100).round();
  }

  static ({int done, int total}) computeEpicPoints(
    String epicId,
    List<WorkItem> allProjectItems,
  ) {
    var done = 0;
    var total = 0;
    for (final item in allProjectItems) {
      if (item.isStory && item.parentId == epicId) {
        total += item.points;
        if (item.status == IssueStatus.done) {
          done += item.points;
        }
      }
    }
    return (done: done, total: total);
  }

  static bool subtreeMatchesFilter(
    WorkItem node,
    List<WorkItem> allProjectItems,
    Set<String> filteredIds, {
    Set<String>? visited,
  }) {
    final seen = visited ?? <String>{};
    if (!seen.add(node.id)) return false;

    if (filteredIds.contains(node.id)) return true;
    final children = allProjectItems.where((c) => c.parentId == node.id);
    for (final child in children) {
      if (subtreeMatchesFilter(
        child,
        allProjectItems,
        filteredIds,
        visited: seen,
      )) {
        return true;
      }
    }
    return false;
  }

  static String? getParentChainLabel(WorkItem item, List<WorkItem> allItems) {
    if (item.parentId == null) return null;
    for (final candidate in allItems) {
      if (candidate.id == item.parentId) {
        return '${candidate.id} · ${candidate.title}';
      }
    }
    return null;
  }

  static List<String> uniqueProjectLabels(
    String projectId,
    List<WorkItem> allItems,
  ) {
    final set = <String>{};
    for (final item in allItems) {
      if (item.projectId == projectId) {
        set.addAll(item.labels);
      }
    }
    final list = set.toList()..sort();
    return list;
  }
}
