using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using Microsoft.Win32;

namespace Granito {
internal static class Paquete {
    public const string Version="0.19.2", Urist="1.1.1", Nombres="1.0.2";
    public const string Config="dfint-data/config.toml", Modulo="dfhooks_dfint.dll", Cargador="dfhooks.dll";
    public const string Mod="mods/comuna_del_granito/", Extra="mods/urist_castellano_nombres/";
    public const string Juego="Dwarf Fortress.exe";
    public static readonly string[] Opciones={"corrector","nombres","parrafos","bestias","pestanas","ayudas","watchdog","corregir_centrado"};
    public static readonly Dictionary<string,byte[]> Datos=new Dictionary<string,byte[]>(StringComparer.OrdinalIgnoreCase);
    public static string Hash(byte[] bytes) {
        using(var sha=SHA256.Create()) return BitConverter.ToString(sha.ComputeHash(bytes)).Replace("-","").ToLowerInvariant();
    }
    public static string Huella(string ruta) {
        if(!File.Exists(ruta)) return null;
        using(var stream=File.OpenRead(ruta))
        using(var sha=SHA256.Create()) return BitConverter.ToString(sha.ComputeHash(stream)).Replace("-","").ToLowerInvariant();
    }
    public static string Grupo(string rel) {
        if(rel.StartsWith(Mod,StringComparison.Ordinal)) return "comuna";
        if(rel.StartsWith(Extra,StringComparison.Ordinal)) return "extra";
        if(rel==Cargador) return "cargador";
        if(new[]{Modulo,Config,"dfint-data/dictionary.csv","dfint-data/encoding.toml",
            "dfint-data/offsets.toml","data/art/curses_640x300.png"}.Contains(rel)) return "urist";
        throw new InvalidDataException("Destino ajeno al paquete: "+rel);
    }
    public static void Cargar() {
        using(var embedded=Assembly.GetExecutingAssembly().GetManifestResourceStream("Paquete.zip"))
        using(var zip=new ZipArchive(embedded,ZipArchiveMode.Read)) {
            var files=new Dictionary<string,byte[]>();
            foreach(var e in zip.Entries) {
                using(var src=e.Open()) using(var dst=new MemoryStream()) {
                    src.CopyTo(dst); files.Add(e.FullName,dst.ToArray());
                }
            }
            var sums=Encoding.UTF8.GetString(files["SHA256SUMS.txt"]).Split(new[]{'\n'},StringSplitOptions.RemoveEmptyEntries);
            if(sums.Length!=files.Count-1) throw new InvalidDataException("Índice de archivos incompleto.");
            foreach(var line in sums) {
                string key=line.Substring(66);
                if(Hash(files[key])!=line.Substring(0,64)) throw new InvalidDataException("Archivo dañado: "+key);
                string rel=null;
                if(key.StartsWith("comuna_del_granito/")) rel="mods/"+key;
                if(key.StartsWith("Urist/Nombres/")) rel="mods/"+key.Substring("Urist/Nombres/".Length);
                foreach(var pref in new[]{"Urist/Traduccion/","Urist/Cargador/"})
                    if(key.StartsWith(pref)) rel=key.Substring(pref.Length);
                if(rel==null) continue;
                Grupo(rel);
                if(rel.Contains("..") || rel.Contains(":") || rel.Contains("\\")) throw new InvalidDataException(key);
                Datos.Add(rel,files[key]);
            }
        }
        foreach(string key in new[]{Modulo,Config,Cargador,Mod+"info.txt",Extra+"info.txt"})
            if(!Datos.ContainsKey(key)) throw new InvalidDataException("Componente incompleto: "+key);
    }
    public static string Destino(string root,string rel) {
        if(!Datos.ContainsKey(rel)) throw new InvalidDataException("Archivo no gestionado: "+rel);
        string file=root;
        foreach(var part in rel.Split('/')) {
            file=Path.Combine(file,part);
            if((Directory.Exists(file)||File.Exists(file)) && (File.GetAttributes(file)&FileAttributes.ReparsePoint)!=0)
                throw new IOException("No se modifican enlaces ni uniones de carpetas: "+file);
        }
        return file;
    }
    public static bool Compatible(string root) {
        string exe=Path.Combine(root,Juego);
        return Huella(exe)=="3436f0553d6fa17b25716f8b1f034b52e3d9dc30be7f3ddac67cd0ff731d7b16";
    }
    public static IEnumerable<string> Bibliotecas() {
        var roots=new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        foreach(var path in new[]{Registry.GetValue(@"HKEY_CURRENT_USER\Software\Valve\Steam","SteamPath",null) as string,
            Registry.GetValue(@"HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Valve\Steam","InstallPath",null) as string,
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86),"Steam")}) {
            if(String.IsNullOrEmpty(path)||!Directory.Exists(path)) continue;
            roots.Add(path);
            string file=Path.Combine(path,@"steamapps\libraryfolders.vdf");
            if(File.Exists(file)) {
                foreach(Match m in Regex.Matches(File.ReadAllText(file),"\"path\"\\s*\"([^\"]+)\""))
                    roots.Add(m.Groups[1].Value.Replace(@"\\",@"\"));
            }
        }
        foreach(string path in roots) yield return Path.Combine(path,@"steamapps\common\Dwarf Fortress");
    }
    public static string DFHack(string root,out bool activo) {
        string ini=Path.Combine(root,"dfhooks_dfhack.ini");
        string enlace=File.Exists(ini)?File.ReadAllText(ini).Trim().Trim('"'):"";
        if(enlace!=""&&!Path.IsPathRooted(enlace)) enlace=Path.Combine(root,enlace);
        activo=File.Exists(Path.Combine(root,Cargador)) &&
            (File.Exists(enlace)||File.Exists(Path.Combine(root,"dfhooks_dfhack.dll")));
        var dirs=new List<string>();
        if(File.Exists(enlace)) dirs.Add(Path.GetDirectoryName(enlace));
        dirs.Add(Path.Combine(root,"hack"));
        if(!activo) dirs.AddRange(Bibliotecas().Select(x=>Path.Combine(x,"hack")));
        foreach(string dir in dirs.Distinct()) {
            string dll=Path.Combine(dir,"dfhack.dll");
            if(!File.Exists(dll)) continue;
            var text=Encoding.ASCII.GetString(File.ReadAllBytes(dll));
            var m=Regex.Match(text,@"\x00(\d{2}\.\d{2}(?:\.\d+)?-r\d+)\x00");
            return m.Success?m.Groups[1].Value:"versión desconocida";
        }
        return activo?"versión desconocida":"";
    }
    public static string VersionMod(string root,string prefix) {
        var file=Destino(root,prefix+"info.txt");
        if(!File.Exists(file)) return "";
        return Regex.Match(File.ReadAllText(file),@"\[DISPLAYED_VERSION:([^\]]+)\]").Groups[1].Value;
    }
    public static bool Compartido(string root) {
        return Directory.EnumerateFiles(root,"dfhooks_*").Any(f=>
            !Path.GetFileName(f).Equals(Modulo,StringComparison.OrdinalIgnoreCase) &&
            (f.EndsWith(".ini",StringComparison.OrdinalIgnoreCase)||f.EndsWith(".dll",StringComparison.OrdinalIgnoreCase)));
    }
    public static string LeerConfig(string root) {
        var path=Destino(root,Config);
        return File.Exists(path)?File.ReadAllText(path, new UTF8Encoding(false,true)):Encoding.UTF8.GetString(Datos[Config]);
    }
    static Regex Entrada(string key) {
        return new Regex(@"(?m)^([ \t]*"+key+@"[ \t]*=[ \t]*)(true|false)([ \t]*(?:#[^\r\n]*)?\r?)$");
    }
    public static bool Valor(string text,string key) {
        var m=Entrada(key).Match(text);
        return !m.Success || m.Groups[2].Value=="true";
    }
    public static byte[] Configurar(string text,IDictionary<string,bool> choices) {
        var section=Regex.Match(text,@"(?m)^\[settings\][ \t]*\r?$");
        if(!section.Success) throw new InvalidDataException("Falta [settings] en config.toml. Se conserva el archivo original.");
        int start=section.Index+section.Length;
        var next=Regex.Match(text.Substring(start),@"(?m)^[ \t]*\[");
        int end=next.Success?start+next.Index:text.Length;
        string data=text.Substring(start,end-start);
        foreach(var kv in choices) {
            var pattern=Entrada(kv.Key);
            var value=kv.Value?"true":"false";
            if(pattern.IsMatch(data)) data=pattern.Replace(data,m=>m.Groups[1].Value+value+m.Groups[3].Value);
            else {
                if(Regex.IsMatch(data,@"(?m)^\s*"+kv.Key+@"\s*="))
                    throw new InvalidDataException("Revisa la opción "+kv.Key+" en config.toml.");
                data=data.TrimEnd()+"\n"+kv.Key+" = "+value+"\n";
            }
        }
        return Encoding.UTF8.GetBytes(text.Substring(0,start)+data+text.Substring(end));
    }
}
}
