# Security

Report vulnerabilities privately through GitHub's "Report a vulnerability" option on this repository. Do not open a public issue for security problems.

Please include the affected file or screen, steps to reproduce, and the impact you expect.

The Supabase anon key in `lib/main.dart` is public by design. Access is controlled by the row level security policies in `database_setup.sql`. Reports about missing or weak policies are in scope.
