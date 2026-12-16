args <- commandArgs(trailingOnly=TRUE)
input <- if(length(args)) args[1] else 'food-cpi-major-middle.csv'
d <- read.csv(input, fileEncoding='UTF-8-BOM', stringsAsFactors=FALSE)
stopifnot(identical(names(d),c('date','item_code','item_name','level','cpi','yoy_pct')), !anyNA(d), all(is.finite(d$cpi)), all(d$cpi>0), all(is.finite(d$yoy_pct)), !anyDuplicated(d[c('date','item_code')]))
labels <- c('食物類','穀類及其製品','肉類','肉類製品','蛋類','水產品','加工水產品','蔬菜','加工蔬菜','水果','加工水果','乳類','食用油','調味品','酒','非酒精性飲料及材料','調理食品','外食費','其他食品')
codes <- c('F',paste0('F-',1:18))
stopifnot(setequal(unique(d$item_code),codes), all(format(as.Date(d$date),'%Y-%m-01')==d$date))
result <- list(); diagnostics <- data.frame()
for(i in seq_along(codes)) {
 x <- d[d$item_code==codes[i],]; x <- x[order(x$date),]
 stopifnot(all(x$item_name==labels[i]),all(x$level==if(i==1)'大類' else '中類'))
 complete <- identical(x$date,format(seq(as.Date(min(x$date)),as.Date(max(x$date)),by='month')))
 x$trend <- x$seasonal <- x$residual <- x$z <- NA_real_
 if(complete && nrow(x)>=24) {
 fit <- stl(ts(log(x$cpi),frequency=12),s.window=13,t.window=21,l.window=13,s.degree=1,t.degree=1,l.degree=1,s.jump=1,t.jump=1,l.jump=1,robust=TRUE,inner=1,outer=15)
 x$trend <- as.numeric(fit$time.series[,'trend']); x$seasonal <- as.numeric(fit$time.series[,'seasonal']); x$residual <- as.numeric(fit$time.series[,'remainder'])
 if(sd(x$residual)>0) x$z <- (x$residual-mean(x$residual))/sd(x$residual)
 stopifnot(max(abs(log(x$cpi)-x$trend-x$seasonal-x$residual))<1e-10)
 }
 diagnostics <- rbind(diagnostics,data.frame(code=codes[i],months=nrow(x),complete=complete,recomposition_error=if(complete)max(abs(log(x$cpi)-x$trend-x$seasonal-x$residual)) else NA))
 result[[i]] <- x
}
out <- do.call(rbind,result)
# No JSON package required; strings are known labels validated above.
num <- function(x) ifelse(is.finite(x),sprintf('%.17g',x),'null')
lines <- vapply(seq_len(nrow(out)),function(i){r<-out[i,];paste0('{"date":"',substr(r$date,1,7),'","code":"',r$item_code,'","name":"',r$item_name,'","cpi":',num(r$cpi),',"yoy":',num(r$yoy_pct),',"T":',num(r$trend),',"S":',num(r$seasonal),',"E":',num(r$residual),',"z":',num(r$z),'}')},'')
writeLines(paste0('window.CPI_DATA=[',paste(lines,collapse=','),'];'),'data.js',useBytes=TRUE)
write.csv(diagnostics,'validation.csv',row.names=FALSE)
yoydiff <- c()
for(code in codes){x<-out[out$item_code==code,];for(j in seq_len(nrow(x))){dt<-as.Date(paste0(x$date[j],'-01')); y<-as.integer(format(dt,'%Y'))-1; key<-paste0(y,format(dt,'-%m'));k<-match(key,substr(x$date,1,7));if(!is.na(k))yoydiff<-c(yoydiff,abs(100*(x$cpi[j]/x$cpi[k]-1)-x$yoy[j]))}}
writeLines(c(paste('Rows:',nrow(d)),paste('Months:',length(unique(d$date))),paste('Range:',min(d$date),max(d$date)),paste('Maximum official YoY rounding difference (pp):',max(yoydiff)),paste('R:',R.version.string)),'validation-summary.txt')
cat(readLines('validation-summary.txt'),sep='\n')
