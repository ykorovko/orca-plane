## ADDED Requirements

### Requirement: Remember the Git project for Start
The panel SHALL remember each explicit Git project selection for the current Plane server, workspace and project. Start SHALL preselect that repository from the list or detail after a reload and allow the user to change it. Disconnect SHALL clear saved selections.

#### Scenario: Choose once
- **WHEN** a user picks a repository, cancels Start and reopens the panel on another ticket in that Plane project
- **THEN** Start preselects the chosen repository without having created a workspace

#### Scenario: Separate projects
- **WHEN** a user picks different repositories for two Plane projects
- **THEN** Start shows each project's own choice

#### Scenario: No saved choice
- **WHEN** Start has no saved choice
- **THEN** it selects the only Git project if there is one and otherwise requires a choice before confirmation

#### Scenario: Repository removed
- **WHEN** the saved Git project is unavailable
- **THEN** Start requires an explicit replacement before confirmation
