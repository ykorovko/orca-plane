## Decisions

Store Orca project IDs in a persistent panel atom. Key each choice by the Plane server, workspace slug and stable project ID. A renamed Plane project keeps its choice. Clear the choices on disconnect.

Save when the user selects a project. They can set the default and cancel without creating a workspace. Use the same selected repository for the picker and the Start request. When a saved repository disappears, ask for a replacement even if only one remains.
