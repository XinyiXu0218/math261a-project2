# MATH 261A Paper 2 | Daily AQI in four California counties

Student / proposal author: Xinyi  
Submission deadline: December 14, 2026  
Status: AI-generated worked reference, prepared December 14, 2026. No submission has been made.

## Question and files

How much did seasonal mean AQI change across Santa Clara, Los Angeles, Sacramento and Fresno counties in 2024?

- Paper2.qmd and style.css contain the Quarto paper and print layout.
- Paper2.html and Paper2.pdf are the standalone HTML and four-page PDF.
- R/analysis.R checks coverage, fits the additive and interaction models, computes diagnostics and date-based Newey–West intervals, and repeats the comparison on shared dates.
- data/daily.zip preserves the original national EPA archive.
- output/ contains the two plotted figures, contrasts.csv with lag sensitivity, and analysis.txt with the numerical checks. SC means Santa Clara.

## Data and reuse

U.S. EPA AirData, [Daily AQI by County, 2024](https://aqs.epa.gov/aqsweb/airdata/daily_aqi_by_county_2024.zip), obtained December 14, 2026. The EPA identifies AQS ambient monitoring data as [public domain](https://www.epa.gov/outdoor-air-quality-data/do-i-need-request-permission-use-monitoring-data-and-graphics-airdata). See the [county definition](https://aqs.epa.gov/aqsweb/documents/aqi/aqi_data.html). Archive MD5 is 01ca31ff43dd595c046fba256ae5137c. A new download may reflect EPA revisions.

## Reproduce from the Project2 directory

Use base R 4.5.0, Quarto CLI 1.8.27 and WeasyPrint 70.0 with Liberation fonts. No additional R packages are required.

```sh
Rscript --vanilla R/analysis.R > output/analysis.txt
quarto render Paper2.qmd
weasyprint Paper2.html Paper2.pdf
```

The script downloads the EPA file if missing. The figures update when rendered. Numerical tables and narrative in the QMD are transcribed from the reference run. Check them against the output after any data or method change. Expect 1,461 records, 16 fitted means, F = 27.598 and a Los Angeles versus Santa Clara summer interaction near 66.34. The 95% intervals describe a hypothetical repeated daily process with weak dependence. They do not quantify uncertainty in the observed arithmetic means as historical facts.

## External resources and AI use

The student supplied the assignment and completed proposal. OpenAI ChatGPT retrieved EPA data and documentation, generated and ran all R code, chose the additional date-based sensitivity analyses, interpreted results, produced plots, wrote all report prose, tables, styling and this README, rendered the files and inspected the PDF. Statistical reference: Newey and West (1987), [Econometrica 55, 703–708](https://doi.org/10.2307/1913610). Software includes R (R Core Team), Quarto (Posit) and WeasyPrint (CourtBouillon). Prior AI involvement in the proposal is unknown.

The assignment requires student-produced text and code. Use this example to check independent work. Verify proposal approval, give your full name, and accurately describe all assistance in both your own README and paper. The final submission requires the PDF and a GitHub repository link.
