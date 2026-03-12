# Vancouver Building Permits Dashboard (R Shiny)

An interactive R Shiny dashboard for exploring building permit data from the City of Vancouver (2017--present). This is an individual re-implementation of the [team project](https://github.com/UBC-MDS/DSCI-532_2026_25_building_permits) (originally built with Python Shiny) using R Shiny.

## Live App

> **Deployed on Posit Connect Cloud:** [https://019ce426-04ea-1b03-22a1-5977ff3bd7e8.share.connect.posit.cloud](https://019ce426-04ea-1b03-22a1-5977ff3bd7e8.share.connect.posit.cloud)

## Features

- **Date range filter** to narrow permits by issue date
- **Work type filter** (checkbox group) to select specific permit categories
- **Neighbourhood dropdown** to focus on a single area
- **Value boxes** showing total permits issued and average processing time
- **Permit volume over time** line chart
- **Top neighbourhoods** bar chart

## Installation

### Prerequisites

- R >= 4.3
- The following R packages:

```r
install.packages(c("shiny", "bslib", "bsicons", "dplyr", "readr", "ggplot2", "lubridate", "scales"))
```

### Clone the repository

```bash
git clone git@github.com:mehmetimga/-individual-building-permits.git
cd -individual-building-permits
```

### Run the app locally

```r
shiny::runApp()
```

The app will open in your default browser (usually at `http://127.0.0.1:port`).

## Data

The dataset comes from the [City of Vancouver Open Data Portal](https://opendata.vancouver.ca/explore/dataset/issued-building-permits/information/) and contains building permits issued from 2017 onwards. The GeoJSON file provides neighbourhood boundaries for Vancouver.

## License

MIT
