# ============================================================
# SUMMARY REPORT - RENT DATA
# A (context) -> M (method) -> A^-1 (interpretation)
# ============================================================

#install.packages(c("ggplot2", "ggcorrplot", "car"))


library(ggplot2)
library(ggcorrplot)
library(car)        

# -----LOAD DATA ----------------
df <- read.csv("train_1.csv")[, -1]              

# A: CONTEXT -> Data Cleaning
str(df)
summary(df)
nrow(df)

# Missing values (needed for the limitations)
colSums(is.na(df))          
sum(!complete.cases(df))      
mean(!complete.cases(df))     

# Categorical variables as factors
df$district    <- as.factor(df$district)
df$energy_cert <- as.factor(df$energy_cert)

# EDA----


# Check distribution of rent for right-skewness to justify log transformation

ggplot(df, aes(x = rent)) + geom_histogram(bins = 30, color = "black")
ggplot(df, aes(x = log(rent))) + geom_histogram(bins = 30, color = "black")

# 2) Surface vs rent

ggplot(df, aes(x = surface_m2, y = rent)) +
  geom_point(alpha = 0.3) + geom_smooth(method = "loess")
ggplot(df, aes(x = log(surface_m2), y = log(rent))) +
  geom_point(alpha = 0.3) + geom_smooth(method = "lm")

# 3) District ordered by median rent
ggplot(df, aes(x = reorder(district, rent, median, na.rm = TRUE), y = rent)) +
  geom_boxplot() + coord_flip() + labs(x = "district")

# 4) Correlation matrix (numeric variables)
vars <- c("rent", "surface_m2", "n_photos", "listing_days",
          "metro_dist_m", "building_age")
corr_matrix <- cor(df[, vars], use = "pairwise.complete.obs")
p_matrix    <- cor_pmat(df[, vars])
ggcorrplot(corr_matrix, method = "square", hc.order = TRUE, lab = TRUE,
           lab_size = 3, p.mat = p_matrix, insig = "blank",
           colors = c("#E46726", "white", "#6D9EC1"),
           title = "Correlation Matrix")

# M: METHOD ----

# Complete cases so all models use the same rows
df_cc <- na.omit(df)
nrow(df_cc)

#M1. t-test: elevator vs no elevator ----
t.test(log(rent) ~ elevator, data = df_cc)

# Do flats with elevator differ in other things? 
tapply(df_cc$surface_m2,   df_cc$elevator, mean)
tapply(df_cc$building_age, df_cc$elevator, mean)
table(df_cc$district, df_cc$elevator)

#M2. Simple regression ----
m_simple <- lm(log(rent) ~ surface_m2, data = df_cc)
summary(m_simple)
confint(m_simple)

#M3. Multiple regression ----
m_multi <- lm(log(rent) ~ ., data = df_cc)
summary(m_multi)
confint(m_multi)

# Compare both models
c(simple = summary(m_simple)$adj.r.squared,
  multi  = summary(m_multi)$adj.r.squared)
AIC(m_simple, m_multi)

# Effects as % change in rent: (exp(coef) - 1) * 100
co <- coef(m_multi); ci <- confint(m_multi)
keep <- !grepl("^district|^energy_cert|Intercept", names(co))
tab <- data.frame(
  effect_pct = round((exp(co[keep]) - 1) * 100, 1),
  ci_low     = round((exp(ci[keep, 1]) - 1) * 100, 1),
  ci_high    = round((exp(ci[keep, 2]) - 1) * 100, 1),
  p_value    = round(summary(m_multi)$coefficients[keep, 4], 3)
)
tab



# A^-1: INTERPRETATION----


# Assumptions: residuals vs fitted (linearity, constant variance), Q-Q (normality)
par(mfrow = c(2, 2)); plot(m_multi); par(mfrow = c(1, 1))

# Collinearity
v <- vif(m_multi)
v
cor(df_cc[, c("rooms", "total_rooms", "bathrooms", "surface_m2")])

# Influential points
cooks <- cooks.distance(m_multi)
sum(cooks > 4 / nrow(df_cc))
head(sort(cooks, decreasing = TRUE))

# Robustness: drop a suspicious variable and compare coefficients
m_alt <- update(m_multi, . ~ . - total_rooms)
cbind(multi = coef(m_multi)[c("rooms", "bathrooms", "surface_m2")],
      alt   = coef(m_alt)[c("rooms", "bathrooms", "surface_m2")])