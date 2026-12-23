# Madrid Rent Price Analysis: Multiple Linear Regression in R
University project.


## Goal
Identify which property characteristics are associated with rent in Madrid.

## Data
1,819 complete rental listings, including rent, surface area, district,
floor, amenities, energy certificate, metro distance and building age.
The dataset is not included in this repository.

## Methods
- Data cleaning and missing value checks
- Exploratory analysis and correlation matrix
- Log transformation of rent
- t-test, simple and multiple linear regression
- Diagnostics: residual plots, VIF, Cook's distance

## Results
The model explains about 79% of the variation in log rent
(adjusted R² = 0.789).

| Factor (other variables held constant) | Difference in rent |
|---|---|
| Elevator | +36% |
| Parking | +15% |
| Extra 10 m² of surface | +8% |
| Terrace | +7% |
| Furnished | +6% |
| Air conditioning | +5% |
| One floor higher | +4% |
| 100 m farther from the metro | -3.5% |
| Building 10 years older | -3% |

Compared with the reference district, rent is higher in Salamanca
(+156%), Retiro (+108%), Chamberí (+93%) and Centro (+87%).

## Limitations
- Results are associations, not proof of cause and effect.
- Only listings with no missing values were used, which may introduce bias.
