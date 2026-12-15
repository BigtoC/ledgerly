---
title: What's Not Included
description: Features the current build intentionally does not include.
sidebar:
  order: 4
---

Ledgerly intentionally stays focused. The shipped product does **not**
include:

- bank sync
- cloud sync (the optional backup to your own Google Drive is a one-way
  snapshot, not sync)
- budget planning
- crypto wallet sync (the `pending_transactions` table supports
  blockchain-source rows, but the sync flow and wallet management UI
  are not implemented)
- CSV import/export
- account transfers or credit-card payoff flows
- automatic categorization or AI memo suggestions

Charts, recurring transactions, and multi-currency conversion, which
were Phase 2 stretch goals, have now shipped. The app stays fast,
understandable, and centered on manual logging.