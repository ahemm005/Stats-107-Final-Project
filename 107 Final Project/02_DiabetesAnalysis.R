# ==========================================
# 02_DiabetesAnalysis.R
# Analysis of Median Household Income vs. Diabetes Prevalence
# ==========================================

# 1. Load required libraries
library(tidyverse)
library(ggplot2)

# 2. Load the clean dataset from 01_DataCleaning.R
new_data <- read.csv("cleaned_county_data.csv")

# 3. Filter dataset for specific disease (Diabetes)
diabetes_data <- new_data %>% 
  filter(MeasureId == "DIABETES")
#diabetes_data contains data from counties 

view(diabetes_data)

# 4. Summary statistics for key variables
summary(diabetes_data$Median_Household_Income)
summary(diabetes_data$Data_Value)
# Median_Household_income between $25,425 and $178,707 for all counties with diabetes prevelance
# Data_Value reprsents the percentage of adults in the county diagnosed with that disease
# Percentage of Diabetes Prevelance range from 4.90% to 25.50%, avg 12.41%

# 5. Regression model
diabetes_data$Median_Household_Income = as.numeric(diabetes_data$Median_Household_Income)

summary(lm(Data_Value ~ Median_Household_Income, data = diabetes_data))
summary(lm(Data_Value ~ I(1/Median_Household_Income), data = diabetes_data)) # Highest R^2
summary(lm(Data_Value ~ log(Median_Household_Income), data = diabetes_data))
summary(lm(log(Data_Value) ~ log(Median_Household_Income), data = diabetes_data))
summary(lm(log(Data_Value) ~ Median_Household_Income, data = diabetes_data))
summary(lm(Data_Value ~ Median_Household_Income + I(Median_Household_Income^2), data = diabetes_data))
#Inverse regression shows best relationship

# 6. Scatter plot with a regression trendline
ggplot(diabetes_data, aes(x = Median_Household_Income, y = Data_Value)) +
  geom_point(alpha = 0.3, color = "steelblue") +
  geom_smooth(method = "lm", formula = y ~ I(1/x), color = "darkred", se = TRUE) +
  labs(
    title = "County Median Household Income vs. Diabetes Prevalence",
    subtitle = "CDC PLACES & US Census ACS Data",
    x = "Median Household Income ($)",
    y = "Diabetes Prevalence (%)"
  )

# 7. Avg household income of above avg prevalence
diabetes_data$aboveavg = ifelse(diabetes_data$Data_Value > 12.41, TRUE, FALSE)
mean(diabetes_data$Median_Household_Income[diabetes_data$aboveavg ==TRUE], na.rm = TRUE)
#mean household income of counties with above avg prevalence is $57,274.96

# Standard Deviations
sd(diabetes_data$Median_Household_Income[diabetes_data$aboveavg == TRUE], na.rm = TRUE)
sd(diabetes_data$Data_Value, na.rm = TRUE)

#8. Diabetes Summary Per region

diabetes_region_summary <- diabetes_data %>%
  group_by(Region) %>%
  summarise(
    number_of_counties = n(),
    mean_diabetes = mean(Data_Value, na.rm = TRUE),
    median_diabetes = median(Data_Value, na.rm = TRUE),
    mean_income = mean(Median_Household_Income, na.rm = TRUE),
    median_income = median(Median_Household_Income, na.rm = TRUE)
  )
diabetes_region_summary

# Results show that the region with the highest diabetes prevelance has the lowest mean and median income
# region with the highest mean and median income has the lowest diabetes prevelance.

#9. Income vs. Diabetes Prevelance by Census Region

ggplot(diabetes_data, aes( x = Median_Household_Income, y = Data_Value, color = Region)) + 
  geom_point(alpha = 0.3) +
  geom_smooth(method = "lm", formula =  y ~ I(1/x), color = "darkred", se = TRUE) +
  facet_wrap(~ Region) +
  labs(
    title = " Median Household Income vs. Diabetes Prevalence by Census Region",
    subtitle = "CDC PLACES & US Census ACS Data",
    x = "Median Household Income ($)",
    y = "Diabetes Prevalence (%)"
  )


####################
# Sctratch notes
#summary(lm(Data_Value ~ log(Median_Household_Income), data = diabetes_data))
#summary(glm(I(Data_Value/100) ~ Median_Household_Income, data = new_data, family = quasibinomial))
# 1- (Residual deviance / null deviance)
# 1 - (50352 / 50540) # only .0037, not significant enough
# summary(lm(Data_Value ~ Median_Household_Income + I(Median_Household_Income^2), data = diabetes_data)) # **
# par(mfrow = c(2, 2))
# plot(model2)







