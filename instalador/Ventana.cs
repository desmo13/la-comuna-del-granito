using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Script.Serialization;
using System.Windows.Forms;

namespace Granito {
internal sealed class Ventana:Form {
    static readonly Color Fondo=Color.FromArgb(25,27,30), PanelF=Color.FromArgb(35,38,42),
        Oro=Color.FromArgb(246,195,103), Marfil=Color.FromArgb(244,239,220), Gris=Color.FromArgb(192,196,200),
        Rojo=Color.FromArgb(167,45,39), Verde=Color.FromArgb(143,216,169);
    readonly TextBox ruta=new TextBox();
    readonly Label estado=new Label(), detalle=new Label(), aviso=new Label(), explicacion=new Label();
    readonly Dictionary<string,CheckBox> cajas=new Dictionary<string,CheckBox>();
    readonly Panel opciones=new Panel();
    readonly CheckBox iniciar=new CheckBox();
    readonly Button aplicar=new Button();
    readonly List<Button> pestanas=new List<Button>();
    readonly ToolTip ayuda=new ToolTip{AutoPopDelay=14000,InitialDelay=380,ReshowDelay=100};
    Gestor gestor;
    bool compatible,hack,ajustando,ocupado;
    string modo="Instalar",versionHack="";
    const string Web="https://github.com/desmo13/la-comuna-del-granito", UWeb="https://github.com/NUXX-G/Urist-Habla-Espaniol";
    const string Titulo="La Comuna del Granito";
    static Font Tipo(float n,bool bold=false) {return new Font("Segoe UI",n,bold?FontStyle.Bold:FontStyle.Regular,GraphicsUnit.Point);}
    static void Poner(Control p,Control c,int x,int y,int w,int h) {c.SetBounds(x,y,w,h);p.Controls.Add(c);}
    static Label Texto(Control p,string s,int x,int y,int w,int h,float n,Color color,bool bold=false) {
        var c=new Label{Text=s,Font=Tipo(n,bold),ForeColor=color,BackColor=Color.Transparent,TextAlign=ContentAlignment.MiddleLeft,UseMnemonic=false};
        Poner(p,c,x,y,w,h);return c;
    }
    static void Estilo(Button b,Color fondo,Color tinta) {
        b.FlatStyle=FlatStyle.Flat;b.FlatAppearance.BorderSize=0;b.BackColor=fondo;b.ForeColor=tinta;b.Font=Tipo(9.5f,true);
        b.Cursor=Cursors.Hand;b.UseVisualStyleBackColor=false;
    }
    static Button Boton(Control p,string s,int x,int y,int w,int h,Action accion) {
        var b=new Button{Text=s};Estilo(b,Color.FromArgb(54,58,62),Marfil);
        b.Click+=(sender,e)=>accion();Poner(p,b,x,y,w,h);return b;
    }
    static void Abrir(string objetivo) {
        try {Process.Start(new ProcessStartInfo(objetivo){UseShellExecute=true});}
        catch(Exception ex){Error(ex);}
    }
    static void Error(Exception ex) {
        Gestor.Log(ex.ToString()); MessageBox.Show(ex.Message,Titulo,MessageBoxButtons.OK,MessageBoxIcon.Warning);
    }
    // Grabado vectorial propio del instalador, sin recursos del juego.
    sealed class Forja:Panel {
        public Forja(){DoubleBuffered=true;BackColor=Color.FromArgb(42,32,31);}
        protected override void OnPaint(PaintEventArgs e) {
            var g=e.Graphics;
            g.ScaleTransform(Width/256f,Height/720f);
            using(var cielo=new LinearGradientBrush(new Rectangle(0,0,256,420),Color.FromArgb(79,35,32),Color.FromArgb(195,68,43),90f))
                g.FillRectangle(cielo,0,0,256,420);
            using(var sol=new SolidBrush(Oro)) g.FillEllipse(sol,96,164,126,126);
            using(var fondo=new SolidBrush(Color.FromArgb(113,44,32)))
            using(var muro=new SolidBrush(Color.FromArgb(63,39,35)))
            using(var roca=new SolidBrush(Color.FromArgb(34,30,30)))
            using(var luz=new SolidBrush(Oro)) {
                for(int y=155;y<320;y+=9)g.FillRectangle(fondo,0,y,256,1);
                g.FillPolygon(fondo,new[]{new Point(0,234),new Point(46,195),new Point(90,239),new Point(119,204),new Point(216,278),new Point(256,209),new Point(256,410),new Point(0,410)});
                for(int i=0;i<5;i++){
                    int x=5+i*53,y=265-(i%3)*26;
                    g.FillRectangle(muro,x,y,23,130);g.FillRectangle(muro,x-3,y,29,7);
                    for(int j=0;j<3;j++)g.FillRectangle(fondo,x,y+14+j*11,23,3);
                }
                g.FillRectangle(roca,0,333,256,390);
                for(int i=0;i<4;i++){
                    int x=64*i;
                    g.FillPolygon(roca,new[]{new Point(x,336),new Point(x+60,302),new Point(x+60,336)});
                    for(int j=0;j<4;j++) g.FillRectangle(luz,x+4+j*14,342,8,14);
                }
                g.FillRectangle(roca,126,244,4,87);
                using(var bandera=new SolidBrush(Color.FromArgb(178,32,31)))
                    g.FillPolygon(bandera,new[]{new Point(130,244),new Point(202,244),new Point(185,262),new Point(202,281),new Point(130,281)});
                PointF[] star=new PointF[10];
                for(int i=0;i<10;i++){
                    double a=i*Math.PI/5-Math.PI/2;int r=i%2==0?13:5;
                    star[i]=new PointF(155+(float)Math.Cos(a)*r,262+(float)Math.Sin(a)*r);
                }
                g.FillPolygon(luz,star);
                g.FillRectangle(luz,23,385,40,3);
                g.FillRectangle(luz,0,0,256,4);
            }
        }
    }
    void Opcion(string k,string texto,string desc,int x,int y,int w=310) {
        var c=new CheckBox{Text=texto,Font=Tipo(9.5f,true),ForeColor=Marfil,UseVisualStyleBackColor=false,Cursor=Cursors.Hand};
        Poner(opciones,c,x,y,w,25);cajas.Add(k,c);ayuda.SetToolTip(c,desc);
        c.CheckedChanged+=(s,e)=>{if(!ajustando) Ajustar(k);};
        c.MouseEnter+=(s,e)=>aviso.Text=desc;c.Enter+=(s,e)=>aviso.Text=desc;
    }
    Ventana() {
        SuspendLayout();
        AutoScaleDimensions=new SizeF(96,96);
        Text=Titulo+"  ·  Instalador 0.19.3";BackColor=Fondo;ForeColor=Marfil;Font=Tipo(9.5f);
        StartPosition=FormStartPosition.CenterScreen;AutoScaleMode=AutoScaleMode.Dpi;AutoScroll=true;
        ClientSize=new Size(990,720);MinimumSize=new Size(700,500);
        MaximizeBox=false;FormBorderStyle=FormBorderStyle.FixedSingle;
        var marca=Icon.ExtractAssociatedIcon(Application.ExecutablePath);if(marca!=null)Icon=marca;
        var side=new Forja();Poner(this,side,0,0,256,720);
        Texto(side,"EDICIÓN   /   0.19.3",23,20,218,25,9,Oro,true);
        Texto(side,"La Comuna\ndel Granito",19,49,234,98,24,Marfil,true);
        Texto(side,"Urist Habla Español",23,404,226,32,14,Marfil,true);
        Texto(side,"NUXX-G   ·   v1.1.1",24,439,210,23,9,Oro,true);
        Texto(side,"Traducción y corrector para\nDwarf Fortress 53.17 de Steam.\nWindows de 64 bits.",24,478,222,72,10,Gris);
        Boton(side,"Consultar versiones",22,576,211,36,Versiones);
        Boton(side,"Copias y registro",22,621,211,36,()=>{Directory.CreateDirectory(Gestor.Base);Abrir(Gestor.Base);});
        Boton(side,"Créditos y licencias",22,666,211,33,Creditos);
        Texto(this,"Carpeta de Dwarf Fortress",284,16,500,35,16,Marfil,true);
        ruta.BackColor=PanelF;ruta.ForeColor=Marfil;ruta.BorderStyle=BorderStyle.FixedSingle;ruta.Font=Tipo(10);
        Poner(this,ruta,286,62,440,29);
        ruta.TextChanged+=(s,e)=>{gestor=null;aplicar.Enabled=false;estado.Text="Pulsa Detectar para revisar esta carpeta.";detalle.Text="";};
        ruta.KeyDown+=(s,e)=>{if(e.KeyCode==Keys.Enter){e.SuppressKeyPress=true;Detectar();}};
        Boton(this,"Examinar",738,56,107,34,Elegir);
        Boton(this,"Detectar",853,56,106,34,Detectar);
        estado.Font=Tipo(9.5f,true);estado.ForeColor=Oro;Poner(this,estado,285,96,678,23);
        detalle.ForeColor=Gris;detalle.AutoEllipsis=true;Poner(this,detalle,285,121,678,27);
        int x=285;
        foreach(string nombre in new[]{"Instalar","Desinstalar","Restaurar"}) {
            string modoLocal=nombre;
            var tab=Boton(this,nombre=="Instalar"?"Instalar o actualizar":nombre,x,157,221,38,()=>Modo(modoLocal));
            pestanas.Add(tab);x+=226;
        }
        explicacion.ForeColor=Gris;Poner(this,explicacion,286,207,670,42);
        opciones.BackColor=PanelF;Poner(this,opciones,285,256,674,288);
        Texto(opciones,"COMPONENTES",16,10,430,21,9,Oro,true);
        Opcion("comuna","La Comuna del Granito  ·  0.19.3","La campaña en castellano requiere DFHack 53.17. Se instala en la carpeta mods.",16,34);
        Opcion("urist","Urist Habla Español  ·  1.1.1","Diccionario de dfint y NUXX-G, módulo de traducción, fuente y caracteres CP850.",345,34);
        Opcion("extra","Nombres de objetos y criaturas","Complemento independiente de nombres de criaturas, plantas y materiales para mundos nuevos. Evita duplicarlo con Workshop.",16,65);
        Opcion("cargador","Cargador compartido dfhooks","Urist requiere este cargador. Si ya existe, se conserva. No se retira si hay otros módulos.",345,65);
        Texto(opciones,"OPCIONES DE URIST",16,108,540,21,9,Oro,true);
        Opcion("corrector","Corrector en tiempo real","Aplica las reglas gramaticales de Urist a textos generados, conversaciones, combates y leyendas.",16,135);
        Opcion("nombres","Nombres compuestos","Traduce las palabras que forman los nombres generados y ajusta su orden.",345,135);
        Opcion("parrafos","Corrección de párrafos","Revisa las descripciones antes de dividirlas en líneas. Requiere el corrector.",16,167);
        Opcion("bestias","Descripciones de criaturas","Traduce las descripciones completas de criaturas generadas, como las bestias olvidadas.",345,167);
        Opcion("pestanas","Pestañas del juego","Traduce títulos y pestañas. Desactívalo en caso de problemas de compatibilidad.",16,199);
        Opcion("ayudas","Ayudas del juego","Incluye las ayudas preparadas al arrancar Dwarf Fortress.",345,199);
        Opcion("watchdog","Atajo de idioma  ·  Ctrl+F2","Permite alternar entre inglés y castellano. Desactívalo si otro complemento usa ese atajo.",16,231);
        Opcion("corregir_centrado","Centrado de la traducción","Urist reajusta la alineación de los títulos traducidos del juego.",345,231);
        Boton(opciones,"DFHack en Steam",466,4,185,26,()=>Abrir("steam://store/2346660"));
        aviso.ForeColor=Gris;Poner(this,aviso,286,555,667,47);
        iniciar.Text="Abrir Dwarf Fortress al terminar";iniciar.ForeColor=Marfil;Poner(this,iniciar,286,627,360,35);
        Estilo(aplicar,Rojo,Marfil);aplicar.Click+=(s,e)=>Aplicar();Poner(this,aplicar,687,620,272,48);
        Texto(this,"Las partidas y los demás mods se conservan. Se hace una copia antes de cada cambio.",286,678,674,30,9,Gris);
        FormClosing+=(s,e)=>{if(ocupado)e.Cancel=true;};
        Shown+=(s,e)=>{if(Height>Screen.FromControl(this).WorkingArea.Height||Width>Screen.FromControl(this).WorkingArea.Width){
            Size=new Size(Math.Min(Width,Screen.FromControl(this).WorkingArea.Width),Math.Min(Height,Screen.FromControl(this).WorkingArea.Height));
            CenterToScreen();} Detectar();};
        Modo("Instalar");
        ResumeLayout(true);
    }
void Elegir() {
        using(var dialog=new FolderBrowserDialog{Description="Carpeta que contiene Dwarf Fortress.exe",SelectedPath=ruta.Text,ShowNewFolderButton=false}) {
            if(dialog.ShowDialog(this)==DialogResult.OK){ruta.Text=dialog.SelectedPath;Detectar();}
        }
    }
    void Detectar() {
        try {
            gestor=null;
            string root=ruta.Text.Trim().Trim('"');
            if(root.Length==0) root=Paquete.Bibliotecas().FirstOrDefault(d=>File.Exists(Path.Combine(d,Paquete.Juego)));
            if(String.IsNullOrEmpty(root)){estado.Text="No se ha encontrado el juego. Elige la carpeta con Examinar.";Modo(modo);return;}
            var g=new Gestor(root); ruta.Text=g.Raiz;
            compatible=Paquete.Compatible(g.Raiz);
            versionHack=Paquete.DFHack(g.Raiz,out hack);
            hack=hack && versionHack.StartsWith("53.17-r");
            string mod=Paquete.VersionMod(g.Raiz,Paquete.Mod), extra=Paquete.VersionMod(g.Raiz,Paquete.Extra);
            bool hook=File.Exists(Paquete.Destino(g.Raiz,Paquete.Modulo));
            string trad=g.Estado.VersionUrist;
            if(trad==null && hook) {
                bool oficial=File.Exists(Path.Combine(g.Raiz,"urist-espaniol","manifiesto.json"))||File.Exists(Path.Combine(g.Raiz,"urist-castellano","manifiesto.json"));
                trad=Paquete.Huella(Paquete.Destino(g.Raiz,Paquete.Modulo))==Paquete.Hash(Paquete.Datos[Paquete.Modulo])?"1.1.1 externa":oficial?"externa":"dfint previo";
            }
            estado.Text=(compatible?"DF 53.17 · Steam x64":"Versión de juego no compatible")+"     /     DFHack "+(versionHack==""?"no detectado":versionHack+(hack?"":" · sin activar o incompatible"));
            estado.ForeColor=compatible?Verde:Oro;
            detalle.Text="Comuna  "+(mod==""?"sin instalar":mod)+"     ·     Urist  "+(trad??"sin instalar")+"     ·     Complemento  "+(extra==""?"sin instalar":extra);
            gestor=g;Modo(g.Pendiente?"Restaurar":modo);
        } catch(Exception ex) {gestor=null;estado.Text="No se ha podido leer esta instalación.";aplicar.Enabled=false;Error(ex);}
    }
    void Modo(string value) {
        modo=value;
        bool instalar=modo=="Instalar",restaurar=modo=="Restaurar";
        ajustando=true;
        for(int i=0;i<3;i++) {
            bool selected=i==(instalar?0:restaurar?2:1);
            Estilo(pestanas[i],selected?Oro:PanelF,selected?Fondo:Marfil);
        }
        explicacion.Text=instalar?"Marca lo que quieras instalar o actualizar. Los componentes principales sin marcar se conservarán.":
            restaurar?"Deshaz la última operación completa. Puedes repetir el proceso para volver a una copia anterior.":
            "Marca los componentes gestionados que quieras retirar o las opciones que quieras desactivar. Los archivos previos se restaurarán.";
        opciones.Visible=!restaurar;
        aplicar.Text=instalar?"Aplicar selección":restaurar?"Restaurar copia":"Retirar selección";
        aplicar.Enabled=gestor!=null && (!instalar||compatible);
        iniciar.Enabled=instalar;if(!instalar) iniciar.Checked=false;
        aviso.Text="";
        foreach(var c in cajas.Values){c.Checked=false;c.Enabled=false;}
        if(gestor!=null) {
            if(restaurar) {
                aplicar.Enabled=gestor.Pendiente||gestor.Estado.Ultima!=null;
                explicacion.Text+="\n"+gestor.Ultimo();
                aviso.Text="Carpeta de copias: "+gestor.Carpeta;
            } else {
                bool loader=File.Exists(Paquete.Destino(gestor.Raiz,Paquete.Cargador));
                foreach(var k in new[]{"comuna","urist","cargador","extra"})
                    cajas[k].Enabled=instalar?(k!="cargador"||!loader):gestor.Tiene(k);
                cajas["cargador"].Text=instalar&&loader?"dfhooks existente · se conserva":"Cargador compartido dfhooks";
                if(instalar) {
                    cajas["comuna"].Checked=hack;
                    cajas["urist"].Checked=true;
                    cajas["cargador"].Checked=!loader;
                    string cfg=Paquete.LeerConfig(gestor.Raiz);
                    foreach(var key in Paquete.Opciones) cajas[key].Checked=Paquete.Valor(cfg,key);
                    if(!compatible) aviso.Text="Este ejecutable del juego no corresponde a la edición compatible. Solo puedes retirar o restaurar archivos.";
                    else if(!hack) aviso.Text="Para la Comuna, instala DFHack desde Steam y ábrelo con el juego una vez. Urist funciona por separado.";
                    else aviso.Text="Pasa el ratón por una opción para consultar su función.";
                } else aviso.Text="Solo se pueden retirar instalaciones gestionadas desde aquí.";
            }
        }
        ajustando=false;Ajustar("");
    }
    void Ajustar(string origen) {
        if(gestor==null||modo=="Restaurar") return;
        ajustando=true;
        bool add=modo=="Instalar",tr=cajas["urist"].Checked;
        foreach(string key in Paquete.Opciones)
            cajas[key].Enabled=add?tr:gestor.Tiene("urist")&&!tr;
        if(add && tr) {
            if(origen=="urist" && cajas["cargador"].Enabled)cajas["cargador"].Checked=true;
            if(!cajas["corrector"].Checked) {cajas["parrafos"].Checked=false;cajas["parrafos"].Enabled=false;}
        }
        if(add&&!tr && origen=="urist")cajas["cargador"].Checked=false;
        if(!add && cajas["corrector"].Checked) cajas["parrafos"].Checked=true;
        aplicar.Enabled=(!add||compatible)&&!gestor.Pendiente&&cajas.Any(p=>p.Value.Checked&&p.Value.Enabled);
        ajustando=false;
    }
    async void Aplicar() {
        if(gestor==null||ocupado)return;
        var grupos=new HashSet<string>();
        var valores=new Dictionary<string,bool>();
        var nombres=new List<string>();
        foreach(var pair in cajas) {
            if(!pair.Value.Checked||!pair.Value.Enabled)continue;
            if(!Paquete.Opciones.Contains(pair.Key)) grupos.Add(pair.Key);
            else if(modo=="Desinstalar") valores[pair.Key]=false;
            nombres.Add(pair.Value.Text);
        }
        bool instalar=modo=="Instalar";
        string pregunta=modo=="Restaurar"?gestor.Ultimo():String.Join("\n",nombres.Select(n=>"•  "+n));
        if(instalar && grupos.Contains("comuna") && !hack) {
            if(MessageBox.Show(this,"Para instalar la Comuna necesitas DFHack 53.17. ¿Abrir su instalación en Steam? Tras activarlo, cierra el juego y pulsa Detectar.",Titulo,MessageBoxButtons.YesNo,MessageBoxIcon.Question)==DialogResult.Yes)
                Abrir("steam://install/2346660");
            return;
        }
        if(instalar&&grupos.Contains("urist")) {
            foreach(var k in Paquete.Opciones) valores[k]=cajas[k].Checked;
            pregunta+="\n\nLas opciones de Urist desmarcadas quedarán desactivadas.";
            if(!gestor.Tiene("urist")&&File.Exists(Paquete.Destino(gestor.Raiz,Paquete.Modulo)))
                pregunta+="\nYa hay una traducción instalada. Se hará una copia antes de sustituirla y se recuperará si retiras Urist.";
            if(grupos.Contains("extra")) pregunta+="\nLos nombres de objetos son opcionales con Urist. Evita duplicarlos si ya usas el complemento del Workshop.";
        }
        if(MessageBox.Show(this,pregunta+"\n\n"+gestor.Raiz+"\n\n¿Quieres continuar?",aplicar.Text,MessageBoxButtons.YesNo,MessageBoxIcon.Question,MessageBoxDefaultButton.Button2)!=DialogResult.Yes)return;
        bool abrir=iniciar.Checked&&instalar;
        string root=gestor.Raiz;
        ocupado=true;Enabled=false;UseWaitCursor=true;aviso.Text="Preparando archivos y verificando las copias…";
        try {
            await Task.Run(()=>gestor.Aplicar(modo,grupos,valores));
            Gestor.Log("Operación completada: "+modo);
            Detectar();
            aviso.Text="Operación completada. Consulta los detalles en Copias y registro.";
            if(abrir) Process.Start(new ProcessStartInfo(Path.Combine(root,Paquete.Juego)){WorkingDirectory=root,UseShellExecute=true});
        } catch(Exception ex) {Error(ex);Detectar();}
        finally {ocupado=false;Enabled=true;UseWaitCursor=false;}
    }
    static string Ultima(string project) {
        using(var client=new WebClient()) {
            client.Headers["User-Agent"]="ComunaGranito/0.19.3";
            var data=client.DownloadString("https://api.github.com/repos/"+project+"/releases/latest");
            var obj=new JavaScriptSerializer().Deserialize<Dictionary<string,object>>(data);
            return ((string)obj["tag_name"]).TrimStart('v','V');
        }
    }
    async void Versiones() {
        if(ocupado)return;
        try {
            ocupado=true;aviso.Text="Consultando las publicaciones oficiales de GitHub…";
            ServicePointManager.SecurityProtocol|=SecurityProtocolType.Tls12;
            string[] proyectos={"desmo13/la-comuna-del-granito","NUXX-G/Urist-Habla-Espaniol"};
            for(int i=0;i<2;i++) {
                string proyecto=proyectos[i], incluida=i==0?Paquete.Version:Paquete.Urist;
                string nueva=await Task.Run(()=>Ultima(proyecto));
                Version a,b;
                string titulo=Version.TryParse(nueva,out a)&&Version.TryParse(incluida,out b)&&a>b?"Nueva versión disponible":"Versiones oficiales";
                if(MessageBox.Show(this,(i==0?Titulo:"Urist Habla Español")+"\nIncluida en el paquete: "+incluida+"\nPublicada: "+nueva+
                    "\n\n¿Abrir la página oficial de descargas?",titulo,MessageBoxButtons.YesNo,MessageBoxIcon.Information)==DialogResult.Yes)
                    Abrir((i==0?Web:UWeb)+"/releases/latest");
            }
            aviso.Text="Consulta finalizada. No se ha instalado ninguna descarga.";
        } catch(Exception ex) {Gestor.Log(ex.ToString());aviso.Text="No se pudo consultar GitHub. La instalación sin conexión sigue disponible.";}
        finally {ocupado=false;}
    }
    void Creditos() {
        try {
            string dir=Path.Combine(Gestor.Base,"Licencias-0.19.3");
            using(var src=System.Reflection.Assembly.GetExecutingAssembly().GetManifestResourceStream("Paquete.zip"))
            using(var zip=new System.IO.Compression.ZipArchive(src,System.IO.Compression.ZipArchiveMode.Read)) {
                foreach(var e in zip.Entries) {
                    if(!e.FullName.StartsWith("licencias/") && !new[]{"CREDITS.md","INSTALACION.md","CHANGELOG.md"}.Contains(e.FullName))continue;
                    var path=Path.Combine(dir,e.FullName);
                    Directory.CreateDirectory(Path.GetDirectoryName(path));
                    using(var from=e.Open())using(var to=File.Create(path))from.CopyTo(to);
                }
            }
            Abrir(dir);
        }catch(Exception ex){Error(ex);}
    }
    [STAThread] static void Main() {
        Application.EnableVisualStyles();Application.SetCompatibleTextRenderingDefault(false);
        Application.ThreadException+=(s,e)=>Error(e.Exception);
        using(var single=new Mutex(false,@"Local\LaComunaDelGranito_Instalacion")) {
            try {
                bool acquired;
                try {acquired=single.WaitOne(0);}catch(AbandonedMutexException){acquired=true;}
                if(!acquired) {MessageBox.Show("Ya hay un instalador abierto.",Titulo);return;}
                Paquete.Cargar();Application.Run(new Ventana());
            } catch(Exception ex){Error(ex);}
        }
    }
}
}
