# Run from Project2 with Rscript R/analysis.R
dir.create("data",showWarnings=FALSE)
dir.create("output",showWarnings=FALSE)
url <- "https://aqs.epa.gov/aqsweb/airdata/daily_aqi_by_county_2024.zip"
z <- "data/daily.zip"
if(!file.exists(z)) download.file(url,z,mode="wb")
if(tools::md5sum(z)!="01ca31ff43dd595c046fba256ae5137c")
  warning("EPA archive differs from reference. Recheck all reported numbers.")
raw <- read.csv(unz(z,"daily_aqi_by_county_2024.csv"),colClasses="character")
names(raw) <- tolower(names(raw))
cc <- c("Santa Clara","Los Angeles","Sacramento","Fresno")
ss <- c("Winter","Spring","Summer","Fall")
x <- subset(raw,state.name=="California" & county.name %in% cc)
d <- data.frame(day=as.Date(x$date),county=factor(x$county.name,cc),
                aqi=as.numeric(x$aqi),sites=as.numeric(x$number.of.sites.reporting))
days <- seq(as.Date("2024-01-01"),as.Date("2024-12-31"),by="day")
stopifnot(!anyNA(d),all(d$day %in% days),!anyDuplicated(d[c("county","day")]))
d <- d[order(d$county,d$day),]
d$season <- factor(as.integer(format(d$day,"%m"))%%12%/%3+1,1:4,ss)
grid <- merge(expand.grid(day=days,county=cc),d,all.x=TRUE)
print(subset(grid,is.na(aqi)))
print(tapply(d$sites,d$county,range))
options(contrasts=c("contr.treatment","contr.poly"))
m0 <- lm(aqi~county+season,d)
m <- lm(aqi~county*season,d)
fit <- function(f) c(rank=f$rank,adjR2=summary(f)$adj.r.squared,AIC=AIC(f),RMSE=sqrt(mean(resid(f)^2)))
print(rbind(additive=fit(m0),interaction=fit(m)))
print(anova(m0,m))
print(coef(m))
d$e <- resid(m)
means <- with(d,tapply(aqi,list(county,season),mean))
print(means)
print(with(d,tapply(aqi,list(county,season),sd)))
print(with(d,table(county,season)))
print(sapply(split(d,d$county),function(a){
  i <- which(diff(as.integer(a$day))==1)
  cor(a$e[i],a$e[i+1])
}))
# Compare summer minus winter, and each difference relative to Santa Clara.
K <- matrix(0,4,16)
K[cbind(1:4,1:4)] <- -1
K[cbind(1:4,9:12)] <- 1
K <- rbind(K,K[2:4,]-K[rep(1,3),])
# Cell mean influence contributions, summed by calendar day for shared shocks.
cell <- as.integer(d$county)+4*(as.integer(d$season)-1)
X <- diag(16)[cell,]
G <- rowsum(X*(d$e/tabulate(cell)[cell]),d$day)
stopifnot(nrow(G)==366)
hac <- function(L){
  V <- crossprod(G)
  for(h in seq_len(L)){
    B <- crossprod(G[(h+1):366,],G[1:(366-h),])
    V <- V+(1-h/(L+1))*(B+t(B))
  }
  se <- sqrt(diag(K%*%V%*%t(K)))
  est <- drop(K%*%as.vector(means))
  data.frame(county=c(cc,paste(cc[-1],"vs SC")),lag=L,est,se,
             low=est-qnorm(.975)*se,high=est+qnorm(.975)*se)
}
out <- do.call(rbind,lapply(c(3,7,14),hac))
print(out)
write.csv(out,"output/contrasts.csv",row.names=FALSE)
common <- subset(d,day %in% days[table(factor(as.character(d$day),levels=as.character(days)))==4])
print(with(common,tapply(aqi,list(county,season),mean)))
print(anova(lm(aqi~county+season,common),lm(aqi~county*season,common)))
print(with(d,table(county,season,aqi>100)))
cols <- c("#345775","#268978","#D58232","#955267")
png("output/boxes.png",units="in",res=240,width=8,height=3.15)
par(mfrow=c(1,4),mar=c(2,2.6,2,0.3),oma=c(0,1.7,0,0),mgp=c(1.6,.4,0),tcl=-.2,las=1)
for(j in 1:4){
  boxplot(aqi~season,subset(d,county==cc[j]),ylim=c(0,240),names=c("Wi","Sp","Su","Fa"),
          col=cols,border="#233844",pch=1,cex=.55,main=cc[j],cex.main=1,bty="n")
  points(1:4,means[j,],pch=23,bg="white",cex=1.15)
}
mtext("Daily AQI",side=2,outer=TRUE,las=0,cex=.85)
dev.off()
png("output/checks.png",units="in",res=240,width=8,height=2.8)
par(mfrow=c(1,3),mar=c(3.3,3.5,.6,.6),mgp=c(2,.6,0),tcl=-.25,cex=.85)
plot(fitted(m),d$e,pch=16,cex=.5,col="#236D8155",xlab="Fitted AQI",ylab="Residual")
abline(h=0,lty=2)
qqnorm(d$e,main="",pch=16,cex=.5,col="#236D81",ylab="Residual",xlab="Normal quantile")
qqline(d$e,lty=2)
a <- subset(d,county=="Los Angeles")
plot(a$day,a$e,type="l",col=cols[2],ylab="Los Angeles residual",xlab="Date in 2024",xaxt="n")
axis(1,days[c(1,92,183,275)],c("Jan","Apr","Jul","Oct"))
abline(h=0,lty=2)
dev.off()
