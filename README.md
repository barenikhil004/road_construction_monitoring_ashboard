# Road Construction Monitoring Dashboard

A comprehensive Flutter-based dashboard for monitoring road construction projects with real-time progress tracking, analytics, and reporting.

## Features

- **Dashboard Overview**: At-a-glance statistics of all projects
- **Project Management**: Track projects from planning to completion
- **Progress Tracking**: Monitor construction stages and completion percentages
- **Performance Analytics**: Compare authority performance and view trends
- **Notifications**: Stay updated with important alerts and notifications
- **Dark & Light Mode**: Adaptive UI with modern design system
- **Responsive Design**: Optimized for desktop, tablet, and mobile devices
- **PDF Reporting**: Generate professional PDF reports for projects
- **Local Database**: Uses Hive for efficient local data storage

## Getting Started

### Prerequisites

- Flutter 3.0.0 or higher
- Dart 2.17.0 or higher

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd road_construction_monitoring_dashboard
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the application:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── core/
│   ├── constants/        # App constants and colors
│   ├── theme/            # Theme configuration
│   ├── layout/           # Responsive layout helpers
│   ├── utils/            # Utility functions and helpers
│   └── widgets/          # Reusable widgets
├── data/
│   ├── database/         # Hive database setup
│   ├── models/           # Data models
│   └── repositories/     # Data repositories
├── features/
│   ├── dashboard/        # Dashboard screen and logic
│   ├── projects/         # Project management features
│   ├── analytics/        # Analytics and charts
│   ├── notifications/    # Notifications system
│   ├── authority_performance/ # Authority performance tracking
│   ├── auth/             # Authentication (mocked for now)
│   └── splash/           # Splash screen
├── providers/            # State management providers
├── routes/               # Navigation routes
└── main.dart             # App entry point
```

## Technologies Used

- **Flutter**: UI framework
- **Hive**: Local NoSQL database
- **Provider**: State management
- **Fl_chart**: Charting and visualizations
- **Printing**: PDF generation
- **go_router**: Navigation

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
