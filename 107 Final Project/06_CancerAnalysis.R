# ==========================================
# 06_CancerAnalysis.R
# Analysis of Median Household Income vs. Cancer Prevalence
# ==========================================

# 1. Load required libraries
library(tidyverse)
library(ggplot2)

# 2. Load the clean dataset from 01_DataCleaning.R
new_data <- read.csv("cleaned_county_data.csv")

# 3. Filter dataset for specific disease (Obesity)
cancer_data <- new_data %>% 
  filter(MeasureId == "CANCER")
#obesity_data contains data from counties 

# 4. Summary statistics for key variables
summary(cancer_data$Median_Household_Income)
summary(cancer_data$Data_Value)
# Median_Household_income between $25,425 and $178,707 for all counties
# Data_Value reprsents the percentage of adults in the county diagnosed with that disease (obesity)
# Percentage of Diabetes Prevelance range from 3.2% to 17.8%, with an average of 9.05%

# 5. Regression models
summary(lm(Data_Value ~ Median_Household_Income, data = cancer_data))
summary(lm(Data_Value ~ I(1/Median_Household_Income), data = cancer_data))
summary(lm(Data_Value ~ Median_Household_Income + I(1/Median_Household_Income), data = cancer_data)) # Highest R^2
summary(lm(Data_Value ~ log(Median_Household_Income), data = cancer_data))
summary(lm(log(Data_Value) ~ Median_Household_Income, data = cancer_data))
summary(lm(log(Data_Value) ~ log(Median_Household_Income), data = cancer_data))
summary(lm(Data_Value ~ Median_Household_Income + I(Median_Household_Income^2), data = cancer_data))
#polynomial inverse regression most significant

# 6. Plot the scatterplot with regression trendline
ggplot(cancer_data, aes(x = Median_Household_Income, y = Data_Value)) +
  geom_point(alpha = 0.3, color = "ivory4") +
  geom_smooth(method = "lm", formula = y ~ x + I(1/x), color = "aquamarine4", se = TRUE) +
  labs(
    title = "County Median Household Income vs. Cancer Prevalence",
    subtitle = "CDC PLACES & US Census ACS Data",
    x = "Median Household Income ($)",
    y = "Cancer Prevalence (%)"
  )

# 7. Avg household income of above avg prevalence
cancer_data$aboveavg = ifelse(cancer_data$Data_Value > 9.05, TRUE, FALSE)
mean(cancer_data$Median_Household_Income[cancer_data$aboveavg ==TRUE], na.rm = TRUE)
#mean household income of counties with above avg prevalence is $65164.75

# Standard deviations
sd(cancer_data$Median_Household_Income[cancer_data$aboveavg == TRUE], na.rm = TRUE)
sd(cancer_data$Data_Value, na.rm = TRUE)

#8. Cancer Per region

cancer_region_summary <-cancer_data %>%
  group_by(Region) %>%
  summarise(
    number_of_counties = n(),
    mean_cancer = mean(Data_Value, na.rm = TRUE),
    median_cancer = median(Data_Value, na.rm = TRUE),
    mean_income = mean(Median_Household_Income, na.rm = TRUE),
    median_income = median(Median_Household_Income, na.rm = TRUE)
  )
cancer_region_summary

# Highest median obesity prevalence: Midwest ( 2nd to lowest median income)
# Lowest median obesity prevalence: South (lowest median income)

ggplot(cancer_data, aes( x = Median_Household_Income, y = Data_Value, color = Region)) + 
  geom_point(alpha = 0.3) +
  geom_smooth(method = "lm", formula = y ~ x + I(1/x), color = "darkred", se = TRUE) +
  facet_wrap(~ Region) +
  labs(
    title = "Median Household Income vs. Cancer Prevalence by Census Region",
    subtitle = "CDC PLACES & US Census ACS Data",
    x = "Median Household Income ($)",
    y = "Cancer Prevalence (%)"
  )

