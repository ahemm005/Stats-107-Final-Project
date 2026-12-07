# ==========================================
# 05_ObesityAnalysis.R
# Analysis of Median Household Income vs. Obesity Prevalence
# ==========================================

# 1. Load required libraries
library(tidyverse)
library(ggplot2)

# 2. Load the clean dataset from 01_DataCleaning.R
new_data <- read.csv("cleaned_county_data.csv")

# 3. Filter dataset for specific disease (Obesity)
obesity_data <- new_data %>% 
  filter(MeasureId == "OBESITY")
#obesity_data contains data from counties 

# 4. Summary statistics for key variables
summary(obesity_data$Median_Household_Income)
summary(obesity_data$Data_Value)
# Median_Household_income between $25,425 and $178,707 for all counties
# Data_Value reprsents the percentage of adults in the county diagnosed with that disease (obesity)
# Percentage of Diabetes Prevelance range from 16.7% to 52.9%, with an average of 37.42%

# 5. Regression models
summary(lm(Data_Value ~ Median_Household_Income, data = obesity_data))
summary(lm(Data_Value ~ I(1/Median_Household_Income), data = obesity_data))
summary(lm(Data_Value ~ log(Median_Household_Income), data = obesity_data)) #*** most significant
summary(lm(log(Data_Value) ~ Median_Household_Income, data = obesity_data))
summary(lm(log(Data_Value) ~ log(Median_Household_Income), data = obesity_data))
summary(lm(Data_Value ~ Median_Household_Income + I(Median_Household_Income^2), data = obesity_data))
#lin-log regression model is the most significant

# 6. Plot the scatterplot with regression trendline
ggplot(obesity_data, aes(x = Median_Household_Income, y = Data_Value)) +
geom_point(alpha = 0.3, color = "lightsteelblue4") +
  geom_smooth(method = "lm", formula = y ~ log(x), color = "hotpink3", se = TRUE) +
  labs(
    title = "County Median Household Income vs. Obesity Prevalence",
    subtitle = "CDC PLACES & US Census ACS Data",
    x = "Median Household Income ($)",
    y = "Obesity Prevalence (%)"
  )

# 7. Avg household income of above avg prevalence
obesity_data$aboveavg = ifelse(obesity_data$Data_Value > 37.42, TRUE, FALSE)
mean(obesity_data$Median_Household_Income[obesity_data$aboveavg ==TRUE], na.rm = TRUE)
#mean household income of counties with above avg prevalence is $59,431.08

# Standard deviations
sd(obesity_data$Median_Household_Income[obesity_data$aboveavg == TRUE], na.rm = TRUE)
sd(obesity_data$Data_Value, na.rm = TRUE)


# 8. Correlation between diabetes and obesity
summary(lm(diabetes_data$Data_Value ~ diabetes_data$Median_Household_Income + obesity_data$Data_Value))
#increases r^2 by 7% to add obesity
summary(lm(diabetes_data$Data_Value ~ obesity_data$Data_Value))
#32% r^2 between eachother WOW
plot(obesity_data$Data_Value ~ diabetes_data$Data_Value, main = "Obesity v Diabetes prevalence", xlab = "diabetes prevalence (%)", ylab = "obesity prevalence (%)")
#strong positive correlation

#7. Obesity Per region

obesity_region_summary <- arthritis_data %>%
  group_by(Region) %>%
  summarise(
    number_of_counties = n(),
    mean_obesity = mean(Data_Value, na.rm = TRUE),
    median_obesity = median(Data_Value, na.rm = TRUE),
    mean_income = mean(Median_Household_Income, na.rm = TRUE),
    median_income = median(Median_Household_Income, na.rm = TRUE)
  )
obesity_region_summary

# Highest median obesity prevalence: South (lowest median income)
# Lowest median obesity prevalence: West (2nd highest median income)

ggplot(obesity_data, aes( x = Median_Household_Income, y = Data_Value, color = Region)) + 
  geom_point(alpha = 0.3) +
  geom_smooth(method = "lm", formula =  y ~ log(x), color = "darkred", se = TRUE) +
  facet_wrap(~ Region) +
  labs(
    title = "Median Household Income vs. Obesity Prevalence by Census Region",
    subtitle = "CDC PLACES & US Census ACS Data",
    x = "Median Household Income ($)",
    y = "Obesity Prevalence (%)"
  )
