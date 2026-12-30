suppressMessages(pkgload::load_all("trabajo/ensanutMX",quiet=TRUE)); options(ensanutMX.carpeta="trabajo/ens/cache")
t<-ensanut_disponible(); o<-lapply(seq_len(nrow(t)),function(i){a<-t$anio[i];b<-t$tabla[i];p<-ensanutMX:::abrir_base(descargar_ensanut(a,b,mensajes=FALSE));v<-p$dic$variables;v<-v[!duplicated(v$variable)&v$variable%in%names(p$datos),]
data.frame(anio=a,tabla=b,orden=seq_len(nrow(v)),variable=v$variable,texto=ensanutMX:::pregunta_plana(v$descripcion),n=vapply(v$variable,function(z)length(unique(na.omit(p$datos[[z]]))),1L))})
write.table(do.call(rbind,o),"trabajo/tmp/inv/preg.tsv",sep="\t",row.names=FALSE,quote=FALSE)
