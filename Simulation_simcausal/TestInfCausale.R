setwd("C:/Users/mathe/OneDrive/Bureau/Github/INF_CAUSAL/Simulation_simcausal")
rm(list=ls())

#Permet de simuler des données
library(simcausal)

#On teste de créer un modèle simple X->Y
D1_def=DAG.empty() + 
  node("X", distr = "rbern", prob = 0.5) + #rbern= bernouilli
  node("Y",distr= "rbern",prob=0.2+0.3*X) #Si X=1 alors Y~B(1/2) sinon Y~B(1/5)
#L'effet causale réel est 0.3


#On fixe le dag (directed acyclic graph)
D1=set.DAG(D1_def)

#On créé les résulats contrefactuelle
D1 = D1 +
  action("X1", nodes = node("X", distr = "rbern", prob = 1)) + 
  action("X0", nodes = node("X", distr = "rbern", prob = 0))

#On défini l'effet causale de X sur Y
D1=set.targetE(D1,outcome="Y",param="X1-X0")

#On affiche le dag
plotDAG(D1)

#Pour simuler un tableau qui suit le dag
data1=sim(D1,n=1000)
head(data1)

#Calculer l'effet causale réel de X sur Y
ATE1_vrai=eval.target(D1, n=1e6)
ATE1_vrai$res #proche de 0.3

ATE_est=function(D){
  df=sim(D,n=1000,verbose=FALSE)
  mean(df$Y[df$X==1])-mean(df$Y[df$X==0])
}

ATE1_est=mean(data1$Y[data1$X==1])-mean(data1$Y[data1$X==0])


##On fait un boxplot de l'effet causale moyen estimé
boxplot(replicate(100,ATE_est(D1)),main="Effet causal moyen naïf")
abline(a=ATE1_vrai$res,b=0,col="red",lwd=2)




#Maintenant on rajoute un facteur de confusion C
D2_def=DAG.empty() + 
  node("C",distr="rbern",prob=0.5)+
  node("X", distr = "rbern", prob = 0.5+0.2*C) + 
  node("Y",distr= "rbern",prob=0.2+0.3*X+0.4*C)

D2=set.DAG(D2_def)

plotDAG(D2)

D2 = D2 +
  action("X1", nodes = node("X", distr = "rbern", prob = 1)) + 
  action("X0", nodes = node("X", distr = "rbern", prob = 0))


D2=set.targetE(D2,outcome="Y",param="X1-X0")

ATE2_vrai=eval.target(D2, n=1e6)
ATE2_vrai$res

##On fait un boxplot de l'effet causale moyen estimé
library(marginaleffects)
est2_naif=replicate(100,ATE_est(D2))
est2_regnaif=replicate(100,avg_comparisons(lm(Y ~ X, data = sim(D2,n=100,verbose=FALSE)), variables = "X")$estimate)
est2_regcor=replicate(100,avg_comparisons(lm(Y ~ X + C, data = sim(D2,n=100,verbose=FALSE)), variables = "X")$estimate)

boxplot( data.frame(Naïf = est2_naif,Rég_naïf = est2_regnaif ,Rég_Corr = est2_regcor), main = "Estimation de l'effet causal moyen")
abline(h = ATE2_vrai$res, col = "red", lwd = 2)

