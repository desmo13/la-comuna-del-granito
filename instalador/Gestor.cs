using System;
using System.IO;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;

namespace Granito {
public class Registro {
    public string Ruta, Original, Copia, Actual;
}
public class Estado {
    public string Ultima, VersionUrist;
    public List<Registro> Archivos=new List<Registro>();
}
public class Cambio {
    public string Ruta, Antes, Despues;
}
public class Diario {
    public Estado Previo;
    public string Operacion;
    public List<Cambio> Cambios=new List<Cambio>();
}
internal sealed class Gestor {
    public readonly string Raiz, Carpeta;
    public Estado Estado;
    public bool Pendiente {get{return File.Exists(Path.Combine(Carpeta,"pendiente.txt"));}}
    public static readonly string Base=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"LaComunaDelGranito");
    static readonly JavaScriptSerializer Json=new JavaScriptSerializer();
    public static void Log(string mensaje) {
        try {
            Directory.CreateDirectory(Base);
            File.AppendAllText(Path.Combine(Base,"instalacion.log"),DateTime.Now.ToString("s")+"  "+mensaje+Environment.NewLine);
        } catch(IOException) {} catch(UnauthorizedAccessException) {}
    }
    public Gestor(string dir) {
        Raiz=Path.GetFullPath(dir.Trim().Trim('"')).TrimEnd('\\','/');
        if(!File.Exists(Path.Combine(Raiz,Paquete.Juego))) throw new IOException("Selecciona la carpeta que contiene Dwarf Fortress.exe.");
        Carpeta=Path.Combine(Base,Paquete.Hash(Encoding.UTF8.GetBytes(Raiz.ToUpperInvariant())).Substring(0,20));
        Estado=Leer();
    }
    string EstadoPath {get{return Path.Combine(Carpeta,"estado.json");}}
    string PendientePath {get{return Path.Combine(Carpeta,"pendiente.txt");}}
    Estado Leer() {return File.Exists(EstadoPath)?Json.Deserialize<Estado>(File.ReadAllText(EstadoPath)):new Estado();}
    string Historial(string id) {
        if(id==null||!Regex.IsMatch(id,@"^\d{8}-\d{6}-[a-f0-9]{32}$")) throw new InvalidDataException("Copia no válida.");
        return Path.Combine(Carpeta,id);
    }
    string Copia(string id,string rel) {return Paquete.Destino(Historial(id),rel)+".bak";}
    Diario Abrir(string id) {return Json.Deserialize<Diario>(File.ReadAllText(Path.Combine(Historial(id),"cambios.json")));}
    public bool Tiene(string grupo) {return Estado.Archivos.Any(a=>Paquete.Grupo(a.Ruta)==grupo);}
    public string Ultimo() {
        if(Pendiente) return "Hay una operación interrumpida. Restaura la copia antes de continuar.";
        if(Estado.Ultima==null) return "Todavía no hay operaciones que deshacer.";
        return Abrir(Estado.Ultima).Operacion+"  ·  "+DateTime.ParseExact(Estado.Ultima.Substring(0,15),"yyyyMMdd-HHmmss",null).ToString("dd/MM/yyyy HH:mm");
    }
    static void Guardar(string file,byte[] content) {
        if(content==null) {File.Delete(file);return;}
        Directory.CreateDirectory(Path.GetDirectoryName(file));
        string tmp=file+"."+Guid.NewGuid().ToString("N")+".tmp";
        try {
            using(var f=new FileStream(tmp,FileMode.CreateNew,FileAccess.Write,FileShare.None)) {
                f.Write(content,0,content.Length); f.Flush(true);
            }
            if(File.Exists(file)) File.Replace(tmp,file,null);
            else File.Move(tmp,file);
        } finally {if(File.Exists(tmp))File.Delete(tmp);}
    }
    static void EscribirJson(string file,object value) {Guardar(file,Encoding.UTF8.GetBytes(Json.Serialize(value)));}
    static string Hash(byte[] bytes) {return bytes==null?null:Paquete.Hash(bytes);}
    byte[] Anterior(string id,string rel,string sha) {
        if(sha==null) return null;
        var data=File.ReadAllBytes(Copia(id,rel));
        if(Hash(data)!=sha) throw new InvalidDataException("Copia dañada: "+rel);
        return data;
    }
    string Dest(string rel) {return Paquete.Destino(Raiz,rel);}
    bool Retener(string rel,byte[] bytes) {
        return rel==Paquete.Cargador && bytes==null && Paquete.Compartido(Raiz);
    }
    public void Recuperar() {
        string id=File.ReadAllText(PendientePath);
        var journal=Abrir(id);
        foreach(var c in journal.Cambios.AsEnumerable().Reverse()) {
            string file=Dest(c.Ruta), now=Paquete.Huella(file);
            if(now==c.Antes) continue;
            if(now!=c.Despues) throw new IOException("Otro programa ha cambiado "+c.Ruta+". Revisa la copia antes de continuar.");
            var old=Anterior(id,c.Ruta,c.Antes);
            if(!Retener(c.Ruta,old)) Guardar(file,old);
        }
        EscribirJson(EstadoPath,journal.Previo);
        File.Delete(PendientePath);
        Estado=journal.Previo;
        Log("Recuperada operación interrumpida "+id);
    }
    public void Aplicar(string modo,HashSet<string> grupos,Dictionary<string,bool> opciones) {
        if(System.Diagnostics.Process.GetProcessesByName("Dwarf Fortress").Length>0)
            throw new IOException("Cierra Dwarf Fortress antes de cambiar los archivos.");
        if(Pendiente) {
            if(modo!="Restaurar") throw new IOException("Primero recupera la operación pendiente.");
            Recuperar();return;
        }
        string id=DateTime.Now.ToString("yyyyMMdd-HHmmss")+"-"+Guid.NewGuid().ToString("N");
        var journal=new Diario {Previo=Estado,Operacion=modo+" · "+String.Join(", ",grupos)};
        var nuevo=Leer();
        if(Json.Serialize(nuevo)!=Json.Serialize(Estado)) throw new IOException("La instalación ha cambiado. Vuelve a seleccionar la carpeta.");
        var plan=new Dictionary<string,byte[]>();
        var antes=new Dictionary<string,string>();
        if(modo=="Restaurar") {
            var undo=Abrir(Estado.Ultima);
            nuevo=undo.Previo;
            foreach(var c in undo.Cambios) {
                plan.Add(c.Ruta,Anterior(Estado.Ultima,c.Ruta,c.Antes));
                antes[c.Ruta]=c.Despues;
            }
        } else {
            bool retirar=modo=="Desinstalar";
            bool urist=grupos.Contains("urist");
            if(!retirar) {
                if(!Paquete.Compatible(Raiz)) throw new IOException("El paquete requiere Dwarf Fortress 53.17 de Steam para Windows x64. No se han aplicado cambios.");
                if(grupos.Contains("comuna")) {
                    bool activo;
                    string hack=Paquete.DFHack(Raiz,out activo);
                    if(!activo||!hack.StartsWith("53.17-r")) throw new IOException("Instala y abre DFHack 53.17 con el juego una vez antes de instalar la Comuna.");
                }
                if(urist) {
                    if(!File.Exists(Dest(Paquete.Cargador))&&!grupos.Contains("cargador"))
                        throw new IOException("Falta el cargador dfhooks. Márcalo en la lista.");
                    foreach(var f in Directory.EnumerateFiles(Raiz,"dfhooks_*")) {
                        string nombre=Path.GetFileName(f);
                        if(Regex.IsMatch(nombre,@"(dfint|urist).*\.(ini|dll)$",RegexOptions.IgnoreCase)
                            && !nombre.Equals(Paquete.Modulo,StringComparison.OrdinalIgnoreCase))
                            throw new IOException("Hay un segundo módulo de traducción. Revisa "+nombre+" para evitar una carga doble.");
                    }
                }
            } else if(grupos.Contains("cargador") && (Paquete.Compartido(Raiz) ||
                (!urist && File.Exists(Dest(Paquete.Modulo))))) {
                throw new IOException("El cargador está compartido. Déjalo instalado.");
            }
            nuevo.Ultima=id;
            foreach(var part in Paquete.Datos) {
                string rel=part.Key,grupo=Paquete.Grupo(rel);
                if(!grupos.Contains(grupo)) continue;
                Registro reg=nuevo.Archivos.SingleOrDefault(r=>r.Ruta==rel);
                string now=Paquete.Huella(Dest(rel));
                if(retirar) {
                    if(reg==null) continue;
                    if(rel==Paquete.Cargador && File.Exists(Dest(Paquete.Modulo)) &&
                        !Estado.Archivos.Any(r=>r.Ruta==Paquete.Modulo && r.Original==null))
                        throw new IOException("La traducción anterior necesita el cargador. Desmarca dfhooks.");
                    antes[rel]=reg.Actual;
                    plan.Add(rel,Anterior(reg.Copia,rel,reg.Original));
                    nuevo.Archivos.Remove(reg);
                    continue;
                }
                if(rel==Paquete.Cargador && now!=null) continue;
                if(reg!=null && reg.Actual!=now && rel!=Paquete.Config)
                    throw new IOException("Archivo modificado fuera del instalador: "+rel+". Se ha conservado.");
                byte[] content=part.Value;
                if(rel==Paquete.Config) {
                    bool previo=File.Exists(Dest(rel)) && (reg!=null||File.Exists(Dest(Paquete.Modulo)));
                    string cfg=previo?Paquete.LeerConfig(Raiz):Encoding.UTF8.GetString(content);
                    var valores=new Dictionary<string,bool>(opciones);
                    valores["enable_translation"]=true;
                    content=Paquete.Configurar(cfg,valores);
                }
                if(reg==null) {
                    reg=new Registro{Ruta=rel,Original=now,Copia=id};
                    nuevo.Archivos.Add(reg);
                }
                reg.Actual=Hash(content); antes[rel]=now;plan.Add(rel,content);
            }
            if(urist) nuevo.VersionUrist=retirar?null:Paquete.Urist;
            if(retirar && !urist && opciones.Count>0) {
                var reg=nuevo.Archivos.SingleOrDefault(r=>r.Ruta==Paquete.Config);
                if(reg==null) throw new IOException("Urist no está gestionado por este instalador.");
                var config=Paquete.Configurar(Paquete.LeerConfig(Raiz),opciones);
                antes[reg.Ruta]=reg.Actual;reg.Actual=Hash(config);plan[reg.Ruta]=config;
            }
        }
        if(plan.Count==0) throw new IOException("No hay componentes aplicables a esta operación.");
        Log(modo+" en "+Raiz+" · "+id);
        Directory.CreateDirectory(Historial(id));
        foreach(var job in plan) {
            string file=Dest(job.Key);
            string now=Paquete.Huella(file),after=Hash(job.Value);
            if(now!=antes[job.Key]) throw new IOException("Cambio externo en "+job.Key+". No se ha sobrescrito.");
            if(Retener(job.Key,job.Value)) {Log("Cargador compartido conservado.");continue;}
            // Si el archivo no cambia, sólo se conserva su primera copia de adopción.
            if(now==after && !nuevo.Archivos.Any(r=>r.Ruta==job.Key && r.Copia==id)) continue;
            if(now!=null) {
                string copy=Copia(id,job.Key);
                Directory.CreateDirectory(Path.GetDirectoryName(copy));
                File.Copy(file,copy);
                if(Paquete.Huella(copy)!=now) throw new IOException("No se pudo verificar la copia de "+job.Key);
            }
            if(now!=after) journal.Cambios.Add(new Cambio{Ruta=job.Key,Antes=now,Despues=after});
        }
        EscribirJson(Path.Combine(Historial(id),"cambios.json"),journal);
        Guardar(PendientePath,Encoding.UTF8.GetBytes(id));
        try {
            foreach(var c in journal.Cambios) {
                string file=Dest(c.Ruta);
                if(Paquete.Huella(file)!=c.Antes) throw new IOException("Cambio simultáneo en "+c.Ruta);
                Guardar(file,plan[c.Ruta]);
                if(Paquete.Huella(file)!=c.Despues) throw new IOException("Error de escritura en "+c.Ruta);
                Log("Aplicado "+c.Ruta);
            }
            EscribirJson(EstadoPath,nuevo);
            File.Delete(PendientePath); Estado=nuevo;
        } catch {
            Recuperar();
            throw;
        }
        Log("Finalizada "+id);
    }
}
}
