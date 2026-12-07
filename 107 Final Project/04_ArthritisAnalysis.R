
# Run this code in R!
# ==========================================
# 04_ArthritisAnalysis.R
# Analysis of Median Household Income vs. Arthritis Prevalence
# ==========================================

# 1. Load required libraries
library(tidyverse)
library(ggplot2)

# 2. Load the clean dataset from 01_DataCleaning.R
new_data <- read.csv("cleaned_county_data.csv")

# 3. Filter dataset for specific disease (Arthritis)
arthritis_data <- new_data %>% 
  filter(MeasureId == "ARTHRITIS")

view(arthritis_data)

# 4. Summary statistics for key variables

summary(arthritis_data$Data_Value)
# Data_Value represents the percentage of adults in the counties diagnosed with that disease
# which is about 30% on average

summary(arthritis_data$Median_Household_Income)
# Median_Household_income is $66,406 for all counties with arthritis prevalence which is the same
# across all health outcomes due to same counties

# Filter for counties with above average prevalence
arthritis_data$aboveavg <- ifelse (arthritis_data$Data_Value > 29.76, TRUE, FALSE)
mean(arthritis_data$Median_Household_Income[arthritis_data$aboveavg == TRUE], na.rm = TRUE)
# The average household income for households with above average arthritis prevalence is
# $58,941.43.

# Standard deviations
sd(arthritis_data$Median_Household_Income[arthritis_data$aboveavg == TRUE], na.rm = TRUE)
sd(arthritis_data$Data_Value, na.rm = TRUE)

# 5. Regression model
arthritis_data$Median_Household_Income = as.numeric(arthritis_data$Median_Household_Income)

summary(lm(Data_Value ~ Median_Household_Income, data = arthritis_data))
summary(lm(Data_Value ~ log(Median_Household_Income), data = arthritis_data))
summary(lm(log(Data_Value) ~ Median_Household_Income, data = arthritis_data))
summary(lm(log(Data_Value) ~ log(Median_Household_Income), data = arthritis_data))
summary(lm(Data_Value ~ Median_Household_Income + I(Median_Household_Income^2), data = arthritis_data)) # most significant
summary(lm(Data_Value ~ I(Median_Household_Income^2), data = arthritis_data))
summary(lm(Data_Value ~ I(1/Median_Household_Income), data = arthritis_data))

# 6. Regression plot
ggplot(arthritis_data, aes(x = Median_Household_Income, y = Data_Value)) +
  geom_point(alpha = 0.3, color = "darkblue") +
  geom_smooth(method = "lm", formula = y ~ x + I(x^2), color = "darkred", se = TRUE) +
  labs(
    title = "County Median Household Income vs. Arthritis Prevalence",
    subtitle = "CDC Health & Census Income Data",
    x = "Median Household Income ($)",
    y = "Arthritis Prevalence (%)"
  )

#7. Arthritis Per region

arthritis_region_summary <- arthritis_data %>%
  group_by(Region) %>%
  summarise(
    number_of_counties = n(),
    mean_arthritis = mean(Data_Value, na.rm = TRUE),
    median_arthritis = median(Data_Value, na.rm = TRUE),
    mean_income = mean(Median_Household_Income, na.rm = TRUE),
    median_income = median(Median_Household_Income, na.rm = TRUE)
  )
arthritis_region_summary

# Highest median arthritis prevalence: South (lowest median income)
# Lowest median arthritis prevalence: West (2nd highest median income)

ggplot(arthritis_data, aes( x = Median_Household_Income, y = Data_Value, color = Region)) + 
  geom_point(alpha = 0.3) +
  geom_smooth(method = "lm", formula =  y ~ x + I(x^2), color = "darkred", se = TRUE) +
  facet_wrap(~ Region) +
  labs(
    title = "Median Household Income vs. Arthritis Prevalence by Census Region",
    subtitle = "CDC PLACES & US Census ACS Data",
    x = "Median Household Income ($)",
    y = "Arthritis Prevalence (%)"
  )
