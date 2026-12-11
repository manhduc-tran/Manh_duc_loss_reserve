### ============================================================
### 1. IMPORT DATA & DATA PREPARATION
### Nhập và kiểm tra dữ liệu
### ============================================================

### 1.1. Import State Farm insurance data
### Nhập dữ liệu từ file Excel

library(readxl)

data <- read_excel(
  "C:/Users/Tran Manh Duc/Downloads/Chain ladder method/PP_Auto_Data_Clean_IBNR_final.xlsx",
  sheet = "Data_statefarm"
)

data <- as.data.frame(data)


### 1.2. Check the dataset
### Kiểm tra cấu trúc và chất lượng dữ liệu

head(data)
str(data)
dim(data)
summary(data)
colSums(is.na(data))


### 1.3. Define accident years and development lags
### Xác định năm xảy ra tổn thất và kỳ phát triển

AY <- 1998:2007
Lag <- 1:10


### 1.4. Check data completeness and duplication
### Kiểm tra đủ 100 quan sát và không trùng lặp

stopifnot(nrow(data) == 100)

stopifnot(
  !anyDuplicated(
    data[, c("AccidentYear", "DevelopmentLag")]
  )
)

stopifnot(
  all(data$AccidentYear %in% AY),
  all(data$DevelopmentLag %in% Lag),
  all(data$DevelopmentYear ==
        data$AccidentYear + data$DevelopmentLag - 1),
  all(is.finite(data$CumPaidLoss)),
  all(data$CumPaidLoss > 0)
)


### ============================================================
### 2. CREATE FULL LOSS TRIANGLE
### Xây dựng ma trận tổn thất đầy đủ
### ============================================================

### 2.1. Create an empty 10 x 10 loss triangle
### Tạo ma trận 10 hàng và 10 cột

FullTriangle <- matrix(
  NA_real_,
  nrow = 10,
  ncol = 10,
  dimnames = list(AY, Lag)
)


### 2.2. Insert cumulative paid losses into the triangle
### Đưa Paid Loss vào đúng Accident Year và Development Lag

FullTriangle[
  cbind(
    match(data$AccidentYear, AY),
    match(data$DevelopmentLag, Lag)
  )
] <- data$CumPaidLoss


### 2.3. Display the full loss triangle
### Hiển thị toàn bộ ma trận tổn thất

FullTriangle
View(FullTriangle)


### ============================================================
### 3. CREATE TRAINING TRIANGLE
### Xây dựng Triangle theo từng thời điểm định giá
### ============================================================

### 3.1. Create a training triangle function
### Tạo hàm tự động thay đổi thời điểm định giá

TrainingTriangle <- function(year){
  
  triangle <- FullTriangle
  
  for(i in 1:10){
    
    for(j in 1:10){
      
      ### Calculate the development year
      ### Xác định năm quan sát của từng ô
      
      DevelopmentYear <- AY[i] + Lag[j] - 1
      
      
      ### Remove future observations
      ### Loại bỏ dữ liệu sau thời điểm định giá
      
      if(DevelopmentYear > year){
        
        triangle[i, j] <- NA
        
      }
    }
  }
  
  return(triangle)
}


### 3.2. Generate training triangles for different years
### Tạo Triangle tại từng thời điểm định giá

triangle2003 <- TrainingTriangle(2003)
triangle2004 <- TrainingTriangle(2004)
triangle2005 <- TrainingTriangle(2005)
triangle2006 <- TrainingTriangle(2006)
triangle2007 <- TrainingTriangle(2007)


### 3.3. Display training triangles
### Kiểm tra các Triangle đã tạo

triangle2003
triangle2004
triangle2005
triangle2006
triangle2007


### ============================================================
### 4. CALCULATE LOSS DEVELOPMENT FACTORS (LDF)
### Tính hệ số phát triển tổn thất
### ============================================================

### 4.1. Create a volume-weighted LDF function
### Tạo hàm tính LDF theo phương pháp bình quân gia quyền

CalculateLDF <- function(triangle){
  
  ### Create an empty vector for 9 development factors
  ### Tạo vector chứa 9 hệ số LDF
  
  LDF <- rep(NA_real_, 9)
  
  
  ### Calculate LDF for each development period
  ### Tính LDF từ Lag 1 -> 2 đến Lag 9 -> 10
  
  for(j in 1:9){
    
    ### Identify valid pairs of observations
    ### Chỉ lấy các AY có đủ hai quan sát liên tiếp
    
    valid <- !is.na(triangle[, j]) &
      !is.na(triangle[, j + 1])
    
    
    ### Check data availability
    ### Kiểm tra có đủ dữ liệu để tính LDF không
    
    if(sum(valid) > 0){
      
      denominator <- sum(triangle[valid, j])
      
      
      ### Calculate volume-weighted LDF
      ### Tổng Paid Loss kỳ sau chia tổng Paid Loss kỳ trước
      
      if(denominator > 0){
        
        LDF[j] <- sum(triangle[valid, j + 1]) /
          denominator
        
      }
    }
  }
  
  return(LDF)
}


### 4.2. Calculate LDF for each valuation year
### Tính lại LDF tại từng thời điểm định giá

LDF2003 <- CalculateLDF(triangle2003)
LDF2004 <- CalculateLDF(triangle2004)
LDF2005 <- CalculateLDF(triangle2005)
LDF2006 <- CalculateLDF(triangle2006)
LDF2007 <- CalculateLDF(triangle2007)


### 4.3. Compare development factors across valuation years
### So sánh LDF tại các thời điểm định giá khác nhau

LDFComparison <- data.frame(
  Development = paste(1:9, 2:10, sep = " -> "),
  LDF2003,
  LDF2004,
  LDF2005,
  LDF2006,
  LDF2007
)

View(LDFComparison)


### ============================================================
### 5. CREATE ONE-YEAR-AHEAD BACKTESTING FUNCTION
### Xây dựng hàm kiểm định dự báo trước một năm
### ============================================================

### 5.1. Create the backtesting function
### Tạo hàm dự báo khoản thanh toán trong năm tiếp theo

Backtesting <- function(year){
  
  
  ### 5.2. Generate the training triangle
  ### Tạo Triangle tại thời điểm định giá
  
  triangle <- TrainingTriangle(year)
  
  
  ### 5.3. Estimate development factors
  ### Tính LDF chỉ từ Training Data
  
  LDF <- CalculateLDF(triangle)
  
  
  ### 5.4. Create an empty results table
  ### Tạo bảng trống để lưu kết quả dự báo
  
  result <- data.frame()
  
  
  ### 5.5. Loop through all accident years
  ### Lần lượt kiểm định từng Accident Year
  
  for(i in 1:10){
    
    
    ### Identify the latest development lag
    ### Xác định Development Lag tại thời điểm định giá
    
    j <- year - AY[i] + 1
    
    
    ### Check whether the development lag is valid
    ### Chỉ dự báo nếu có kỳ phát triển tiếp theo
    
    if(j >= 1 && j <= 9){
      
      
      ### Check the availability of LDF and observations
      ### Kiểm tra LDF, dữ liệu hiện tại và dữ liệu thực tế
      
      if(!is.na(LDF[j]) &&
         !is.na(triangle[i, j]) &&
         !is.na(FullTriangle[i, j + 1])){
        
        
        ### 5.6. Identify current cumulative paid loss
        ### Số tiền tích lũy đã thanh toán tại thời điểm định giá
        
        CurrentPaid <- triangle[i, j]
        
        
        ### 5.7. Predict next year's cumulative paid loss
        ### Dự báo Paid Loss tích lũy năm tiếp theo
        
        PredictedCumulative <- CurrentPaid * LDF[j]
        
        
        ### 5.8. Obtain actual cumulative paid loss
        ### Lấy Paid Loss tích lũy thực tế năm tiếp theo
        
        ActualCumulative <- FullTriangle[i, j + 1]
        
        
        ### 5.9. Calculate predicted incremental payment
        ### Tính khoản thanh toán thêm dự kiến trong năm sau
        
        PredictedPayment <- PredictedCumulative -
          CurrentPaid
        
        
        ### 5.10. Calculate actual incremental payment
        ### Tính khoản thanh toán thêm thực tế trong năm sau
        
        ActualPayment <- ActualCumulative -
          CurrentPaid
        
        
        ### 5.11. Calculate prediction error
        ### Tính sai số giữa dự báo và thực tế
        
        Error <- PredictedPayment - ActualPayment
        
        
        ### 5.12. Calculate percentage error
        ### Tính sai số tương đối theo phần trăm
        
        PercentageError <- ifelse(
          ActualPayment == 0,
          NA_real_,
          Error / ActualPayment * 100
        )
        
        
        ### 5.13. Store backtesting results
        ### Lưu toàn bộ kết quả dự báo vào bảng
        
        result <- rbind(
          result,
          data.frame(
            ValuationYear = year,
            TestingYear = year + 1,
            AccidentYear = AY[i],
            DevelopmentLag = j,
            LDF = LDF[j],
            CurrentPaid = CurrentPaid,
            PredictedCumulative = PredictedCumulative,
            ActualCumulative = ActualCumulative,
            PredictedPayment = PredictedPayment,
            ActualPayment = ActualPayment,
            Error = Error,
            PercentageError = PercentageError
          )
        )
      }
    }
  }
  
  return(result)
}


### ============================================================
### 6. PERFORM ROLLING BACKTESTING
### Thực hiện kiểm định qua nhiều thời điểm định giá
### ============================================================

### 6.1. Perform backtesting for individual valuation years
### Thực hiện Backtesting tại từng năm định giá

Backtest2003 <- Backtesting(2003)
Backtest2004 <- Backtesting(2004)
Backtest2005 <- Backtesting(2005)
Backtest2006 <- Backtesting(2006)
Backtest2007 <- Backtesting(2007)


### 6.2. Check individual backtesting results
### Kiểm tra kết quả của từng năm

View(Backtest2003)
View(Backtest2004)
View(Backtest2005)
View(Backtest2006)
View(Backtest2007)


### 6.3. Define rolling valuation years
### Xác định khoảng thời gian Rolling Backtesting

ValuationYears <- 2003:2007


### 6.4. Automatically perform rolling backtesting
### Tự động chạy Backtesting cho tất cả các năm

RollingResults <- do.call(
  rbind,
  lapply(ValuationYears, Backtesting)
)

rownames(RollingResults) <- NULL


### 6.5. Display all rolling backtesting results
### Hiển thị toàn bộ kết quả dự báo

View(RollingResults)


### 6.6. Check the number of predictions
### Kiểm tra số lượng quan sát được dự báo

nrow(RollingResults)

table(RollingResults$ValuationYear)


### ============================================================
### 7. MODEL EVALUATION
### Đánh giá độ chính xác của mô hình
### ============================================================

### 7.1. Create a model evaluation function
### Tạo hàm đánh giá độ chính xác của mô hình

EvaluateModel <- function(result){
  
  
  ### Extract actual, predicted and error values
  ### Trích xuất các biến dùng để đánh giá
  
  Error <- result$Error
  
  Actual <- result$ActualPayment
  
  Predicted <- result$PredictedPayment
  
  
  ### 7.2. Mean Absolute Error (MAE)
  ### Sai số tuyệt đối trung bình
  
  MAE <- mean(abs(Error))
  
  
  ### 7.3. Root Mean Squared Error (RMSE)
  ### Căn bậc hai của sai số bình phương trung bình
  
  RMSE <- sqrt(mean(Error^2))
  
  
  ### 7.4. Bias
  ### Đánh giá xu hướng dự báo cao hoặc thấp
  
  Bias <- mean(Error)
  
  
  ### 7.5. Mean Absolute Percentage Error (MAPE)
  ### Sai số phần trăm tuyệt đối trung bình
  ### Loại bỏ các quan sát Actual Payment bằng 0
  
  valid <- Actual != 0
  
  MAPE <- if(sum(valid) > 0){
    
    mean(abs(Error[valid] / Actual[valid])) * 100
    
  } else {
    
    NA_real_
    
  }
  
  
  ### 7.6. Weighted Absolute Percentage Error (WAPE)
  ### Sai số tuyệt đối tương đối của toàn bộ dự báo
  
  WAPE <- ifelse(
    sum(abs(Actual)) == 0,
    NA_real_,
    sum(abs(Error)) / sum(abs(Actual)) * 100
  )
  
  
  ### 7.7. Aggregate Percentage Error
  ### Sai số tương đối của tổng khoản thanh toán
  
  AggregateError <- ifelse(
    sum(Actual) == 0,
    NA_real_,
    sum(Error) / sum(Actual) * 100
  )
  
  
  ### 7.8. Return all evaluation metrics
  ### Tổng hợp toàn bộ các chỉ tiêu đánh giá
  
  return(
    data.frame(
      N = length(Error),
      TotalPredicted = sum(Predicted),
      TotalActual = sum(Actual),
      TotalError = sum(Error),
      MAE = MAE,
      RMSE = RMSE,
      Bias = Bias,
      MAPE = MAPE,
      WAPE = WAPE,
      AggregateError = AggregateError
    )
  )
}


### ------------------------------------------------------------
### 7.9. OVERALL MODEL PERFORMANCE
### Đánh giá độ chính xác tổng thể của mô hình
### ------------------------------------------------------------

OverallPerformance <- EvaluateModel(RollingResults)

View(OverallPerformance)

OverallPerformance


### ------------------------------------------------------------
### 7.10. MODEL PERFORMANCE BY VALUATION YEAR
### Đánh giá độ chính xác theo từng năm định giá
### ------------------------------------------------------------

Summary <- do.call(
  rbind,
  lapply(
    split(
      RollingResults,
      RollingResults$ValuationYear
    ),
    EvaluateModel
  )
)


### 7.11. Add valuation year to the results table
### Thêm cột Valuation Year vào bảng kết quả

Summary <- data.frame(
  ValuationYear = as.numeric(rownames(Summary)),
  Summary
)

rownames(Summary) <- NULL


### 7.12. Display annual model performance
### Hiển thị kết quả đánh giá theo năm

View(Summary)

Summary


### ------------------------------------------------------------
### 7.13. MODEL PERFORMANCE BY DEVELOPMENT LAG
### Đánh giá độ chính xác theo từng kỳ phát triển
### ------------------------------------------------------------

LagPerformance <- do.call(
  rbind,
  lapply(
    split(
      RollingResults,
      RollingResults$DevelopmentLag
    ),
    EvaluateModel
  )
)


### 7.14. Add development lag to the results table
### Thêm cột Development Lag vào bảng kết quả

LagPerformance <- data.frame(
  DevelopmentLag = as.numeric(rownames(LagPerformance)),
  LagPerformance
)

rownames(LagPerformance) <- NULL


### 7.15. Display model performance by development lag
### Hiển thị kết quả đánh giá theo kỳ phát triển

View(LagPerformance)

LagPerformance
### 9.1. Install the Excel export package
### Chỉ cần cài đặt package một lần

install.packages("writexl")

library(writexl)


### 9.2. Export all backtesting results
### Xuất toàn bộ kết quả phân tích sang Excel

write_xlsx(
  list(
    "LDF Comparison" = LDFComparison,
    "Rolling Backtesting" = RollingResults,
    "Performance by Year" = Summary,
    "Performance by Lag" = LagPerformance,
    "Overall Performance" = OverallPerformance
  ),
  "StateFarm_Backtesting.xlsx"
)


### 9.3. Check the location of the exported file
### Kiểm tra thư mục chứa file vừa xuất

getwd()