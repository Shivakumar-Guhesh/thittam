enum WorkspaceRoute {
  dashboard('Global Dashboard'),
  calendar('Global Calendar'),
  project('Project Workspace'),
  importer('LLM Payload Importer'),
  settings('Settings');

  const WorkspaceRoute(this.label);
  final String label;
}

enum ProjectTab {
  summary('Summary'),
  backlog('Backlog'),
  board('Board'),
  list('List & Tree'),
  calendar('Calendar');

  const ProjectTab(this.label);
  final String label;
}
