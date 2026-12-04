REASON WHY ARCHIEVE LOGGING CANNOT BE ABLE FOR SINGLE PDB

1.Archive logging cannot be enabled for a single PDB because redo/WAL records
2.across all pluggable databases share a single instance-wide log stream and
3. recovery timeline. Enabling archive mode changes server-wide log behavior and
4. requires administrative privileges plus a full instance/service restart, so it
5. applies to the entire container/cluster rather than an isolated database.
