# Base R analysis of shot selection, with one observation per season.
z <- read.csv("data/zones.csv",stringsAsFactors=FALSE)
stopifnot(nrow(z)==120, !anyNA(z), !anyDuplicated(z[c("season","zone")]),
          all(table(z$season)==5), all(z$made>=0 & z$made<=z$attempts),
          sum(z$attempts)==734664)
three <- z$zone %in% c("Corner 3","Above-the-Break 3")
z$threes <- z$attempts*three
z$made3 <- z$made*three
annual <- aggregate(cbind(attempts,threes,made3)~season,z,sum)
stopifnot(all(annual$season==2002:2025), all(annual$threes>0))
annual$share <- 100*annual$threes/annual$attempts
annual$accuracy <- 100*annual$made3/annual$threes
# Simple random sample without replacement from 24 observed seasons
N <- nrow(annual)
n <- 12L
set.seed(281)
picked <- sort(sample.int(N,n,replace=FALSE))
s <- annual$share[picked]
estimate <- mean(s)
se <- sqrt((1-n/N)*var(s)/n)
interval <- estimate+c(-1,1)*qt(.975,n-1)*se
print(annual[c(1,24),])
print(c(sample_mean=estimate,se=se,lower=interval[1],upper=interval[2],
        season_mean=mean(annual$share),pooled=100*sum(annual$threes)/sum(annual$attempts)))

chart <- function(d) {
  par(mar=rep(0,4),family="sans",xaxs="i",yaxs="i")
  plot.new()
  plot.window(xlim=c(1998,2029),ylim=c(12,45))
  navy <- "#152941"
  orange <- "#C54812"
  note <- function(x,y,label,size=1,color=navy,font=1,adj=0)
    text(x,y,label,cex=size,col=color,font=font,adj=c(adj,.5))
  note(1999,42.6,"WNBA   /   SHOT SELECTION                                        2002 – 2025",.92,orange,2)
  note(1999,39.9,"By 2025, more than one in three attempts was a three",1.47,navy,2)
  note(1999,37.9,"Three-point attempts as a percentage of all recorded field goal attempts",1)
  ticks <- seq(15,35,5)
  segments(2002,ticks,2025,ticks,col="#DCE2E7")
  note(2001.4,ticks,paste0(ticks,"%"),.9,adj=1)
  years <- c(2002,2006,2010,2014,2018,2022,2025)
  note(years,13.7,years,.94,adj=.5)
  lines(d$season,d$share,col=orange,lwd=4)
  points(d$season,d$share,pch=21,bg="white",col=orange,lwd=2,cex=.9)
  points(d$season[c(1,24)],d$share[c(1,24)],pch=16,col=orange,cex=1.35)
  note(2002,24.2,sprintf("%.1f%%",d$share[1]),1.1,navy,2)
  note(2025.4,d$share[24],sprintf("%.1f%%",d$share[24]),1.1,navy,2)
}
if(requireNamespace("ragg",quietly=TRUE)) {
  ragg::agg_png("figures/trend.png",1800,980,res=150)
} else {
  png("figures/trend.png",width=1800,height=980,res=150)
}
chart(annual)
invisible(dev.off())
