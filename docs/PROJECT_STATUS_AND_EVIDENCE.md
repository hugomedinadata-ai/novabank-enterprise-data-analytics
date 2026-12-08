# Project Status & Public Evidence

## Public repository
The dedicated public repository is active. The README, architecture diagram, SQL scripts, DAX, Power Query QA, validation notes, interview narrative, and executive infographic are published.

## Confirmed project validation
- Transaction batches: 13 received, 11 processed, 2 quarantined; 84.62% processing rate.
- Transaction amount control: source amount = target amount + quarantine amount; zero difference.
- Financial integration: 1,584 rows, 22 monthly periods, 12 branches, 4 regions, 6 categories.
- SQL source-to-target financial reconciliation: 1,584 rows on each side; zero duplicate keys in the checked datasets; zero row-level differences.
- Target amount precision: DECIMAL(18,6); pre-correction backup retained in the working SQL environment.
- Norte / 2026: revenue 207,172,551.312500 MXN; costs 194,637,924.625000 MXN; net result 12,534,626.687500 MXN; margin approximately 6.05%.

## Power BI visual review
Four pages were reviewed in the local PBIX:
1. Executive Overview.
2. Data Operations & Quality.
3. Financial Intelligence.
4. Business Performance.

The visual screenshots are present in the local delivery package, but binary upload to GitHub has not been completed. The public repository includes an SVG executive infographic summarizing the architecture and selected KPIs.

## Deliverables not currently in GitHub
- Full 1,584-row CSV dataset (only a 12-row schema sample is public).
- Detailed Power BI and SQL screenshots.
- Case-study PDF.
- Executive PowerPoint.
- PBIX (intentionally excluded pending connection and metadata sanitization).

## Publication constraints
The available GitHub connector can create and update text/code files but does not expose a binary upload action for local files. The listed binary artifacts remain available in the local delivery package and must be uploaded through GitHub's web interface or a Git client to appear in the repository.

## Safety and scope
Only synthetic data is used. No local server name, credentials, connection string, or real customer data should be published. This portfolio does not claim a production deployment, security certification, formal regulatory approval, or live banking integration.
