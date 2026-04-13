#==========================================================================
# RNX TOOL PRO - HYBRID v2.3
# FIX v2.3.1:
#   - Cancel flag (volatile bool) en todos los patchers
#   - Stop button activa Cancel -> Timer lo detecta y restaura boton
#   - Fix drain Queue: mensajes bloque unico, splitear linea a linea
#==========================================================================
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

if (-not ("OemPatcher" -as [type])) {
Add-Type -Language CSharp -TypeDefinition @"
using System;
using System.IO;
using System.Threading.Tasks;
using System.Collections.Concurrent;
using System.Security.Cryptography;
public static class OemPatcher {
    public static ConcurrentQueue<string> Q = new ConcurrentQueue<string>();
    public static volatile bool Done   = false;
    public static volatile bool Cancel = false;
    private static string SHA256Hex(byte[] d) { using(var s=SHA256.Create()){return BitConverter.ToString(s.ComputeHash(d)).Replace("-","").ToLower();} }
    public static void Run(string path, string outDir) {
        Done=false; Cancel=false;
        while(Q.Count>0){string x;Q.TryDequeue(out x);}
        Task.Run((System.Action)(()=>{
            var sb=new System.Text.StringBuilder();
            try {
                byte[] bytes=File.ReadAllBytes(path);
                sb.AppendLine("[+] Bytes leidos : "+bytes.Length);
                string sha=SHA256Hex(bytes);
                sb.AppendLine("[+] SHA256 original: "+sha.Substring(0,16)+"...");
                sb.AppendLine("[+] SHA256 completo: "+sha);
                if(Cancel){sb.AppendLine("[!] CANCELADO.");Q.Enqueue(sb.ToString());Done=true;return;}
                if(bytes.Length<512){sb.AppendLine("[!] ABORTANDO: Muy pequeno.");Q.Enqueue(sb.ToString());Done=true;return;}
                if(bytes.Length>512*1024*1024){sb.AppendLine("[!] ABORTANDO: Muy grande.");Q.Enqueue(sb.ToString());Done=true;return;}
                sb.AppendLine("[+] Tamano: OK ("+( bytes.Length/1024/1024)+" MB)");
                string hex=BitConverter.ToString(bytes).Replace("-","");
                if(Cancel){sb.AppendLine("[!] CANCELADO.");Q.Enqueue(sb.ToString());Done=true;return;}
                string[,] pats={{"6465662F6C61","FF68772F6C61"},{"636C61726F2F6C61","FFFFFF68772F6C61"}};
                string[] pdesc={"def/la -> hw/la","claro/la -> hw/la"};
                int changed=0;
                for(int p=0;p<2;p++){
                    if(Cancel)break;
                    int hp=hex.IndexOf(pats[p,0],StringComparison.OrdinalIgnoreCase);
                    if(hp>=0){sb.AppendLine("[+] Patron: "+pdesc[p]+" @ 0x"+(hp/2).ToString("X8"));hex=hex.Replace(pats[p,0],pats[p,1]);changed++;}
                }
                if(Cancel){sb.AppendLine("[!] CANCELADO.");Q.Enqueue(sb.ToString());Done=true;return;}
                if(changed>0){
                    byte[] nb=new byte[hex.Length/2];
                    for(int i=0;i<hex.Length;i+=2)nb[i/2]=Convert.ToByte(hex.Substring(i,2),16);
                    if(!Directory.Exists(outDir))Directory.CreateDirectory(outDir);
                    string fn=Path.GetFileName(path);
                    File.WriteAllBytes(Path.Combine(outDir,fn+".bak"),bytes);
                    long bsz=new FileInfo(Path.Combine(outDir,fn+".bak")).Length;
                    if(bsz!=bytes.Length){sb.AppendLine("[!] ERROR: Backup corrupto.");Q.Enqueue(sb.ToString());Done=true;return;}
                    sb.AppendLine("[+] Backup OK: "+bsz+" bytes");
                    File.WriteAllText(Path.Combine(outDir,fn+".bak.meta.txt"),"=== RNX TOOL PRO v2.3 - BACKUP META ===\nFecha: "+DateTime.Now.ToString("dd/MM/yyyy HH:mm:ss")+"\nArchivo: "+fn+"\nTamano: "+bytes.Length+" bytes\nSHA256: "+sha+"\nTipo: OEM Image\nParches: "+changed+"\n",System.Text.Encoding.UTF8);
                    File.WriteAllBytes(Path.Combine(outDir,fn),nb);
                    byte[] vf=File.ReadAllBytes(Path.Combine(outDir,fn));
                    string hv=BitConverter.ToString(vf).Replace("-","");
                    int cf=0; for(int p=0;p<2;p++){if(hv.Contains(pats[p,1]))cf++;}
                    sb.AppendLine("[+] Post-parche: "+cf+"/"+changed+" confirmados");
                    string sha2=SHA256Hex(nb);
                    sb.AppendLine("[+] SHA256 nuevo: "+sha2.Substring(0,16)+"...");
                    sb.AppendLine("[+] Parches: "+changed+" | Carpeta: "+outDir);
                    sb.AppendLine("[OK] OEMINFO EDITADO CORRECTAMENTE.");
                } else { sb.AppendLine("[?] Patrones no encontrados."); }
            } catch(Exception ex){sb.AppendLine("[!] ERROR: "+ex.Message);}
            sb.AppendLine("[=] ============================");
            Q.Enqueue(sb.ToString()); Done=true;
        }));
    }
}
"@
}

if (-not ("EfsSamsungPatcher" -as [type])) {
Add-Type -Language CSharp -TypeDefinition @"
using System;
using System.IO;
using System.Text;
using System.Threading.Tasks;
using System.Collections.Concurrent;
using System.Security.Cryptography;
public static class EfsSamsungPatcher {
    public static ConcurrentQueue<string> Q = new ConcurrentQueue<string>();
    public static volatile bool Done   = false;
    public static volatile bool Cancel = false;
    private static string SHA256Hex(byte[] d){using(var s=SHA256.Create()){return BitConverter.ToString(s.ComputeHash(d)).Replace("-","").ToLower();}}
    private static int ReplaceExact(byte[] bytes,string oldN,string newN,StringBuilder sb){
        byte[] needle=Encoding.ASCII.GetBytes(oldN); byte[] repl=Encoding.ASCII.GetBytes(newN); int count=0;
        for(int i=0;i<=bytes.Length-needle.Length;i++){
            if(Cancel)return count;
            bool m=true; for(int j=0;j<needle.Length;j++){if(bytes[i+j]!=needle[j]){m=false;break;}}
            if(!m)continue;
            for(int j=0;j<repl.Length;j++)bytes[i+j]=repl[j];
            count++; sb.AppendLine("    [OK] "+oldN+" -> "+newN+" @ 0x"+i.ToString("X8"));
        }
        if(count==0)sb.AppendLine("    [SKIP] "+oldN+" (no encontrado)");
        return count;
    }
    public static void Run(string path,string outDir){
        Done=false; Cancel=false;
        while(Q.Count>0){string x;Q.TryDequeue(out x);}
        Task.Run((System.Action)(()=>{
            var sb=new StringBuilder();
            try{
                byte[] orig=File.ReadAllBytes(path); byte[] bytes=(byte[])orig.Clone();
                sb.AppendLine("[+] Bytes: "+bytes.Length);
                string sha=SHA256Hex(orig);
                sb.AppendLine("[+] SHA256 original: "+sha.Substring(0,16)+"...");
                sb.AppendLine("[+] SHA256 completo: "+sha);
                if(orig.Length<4*1024*1024){sb.AppendLine("[!] ABORTANDO: Muy pequeno. Minimo 4 MB.");Q.Enqueue(sb.ToString());Done=true;return;}
                if(orig.Length>64*1024*1024){sb.AppendLine("[!] ABORTANDO: Muy grande. Max 64 MB.");Q.Enqueue(sb.ToString());Done=true;return;}
                sb.AppendLine("[+] Tamano: OK ("+orig.Length/1024/1024+" MB)");
                if(Cancel){sb.AppendLine("[!] CANCELADO.");Q.Enqueue(sb.ToString());Done=true;return;}
                string raw=Encoding.GetEncoding(1252).GetString(bytes);
                string variant="DESCONOCIDA";
                if(raw.Contains("FactoryApp"))variant="Samsung v3 (A/S moderno)";
                else if(raw.Contains("mps_code"))variant="Samsung v2 (clasica)";
                else if(raw.Contains("nv_data"))variant="Samsung v1 (legacy)";
                bool esim=raw.Contains("esim")||raw.Contains("ESIM");
                sb.AppendLine("[+] Variante: "+variant+" | eSIM: "+(esim?"SI":"NO"));
                var imeiM=System.Text.RegularExpressions.Regex.Match(raw,@"(?<![0-9])([0-9]{15})(?![0-9])");
                if(imeiM.Success)sb.AppendLine("[+] IMEI: "+imeiM.Value);
                var serM=System.Text.RegularExpressions.Regex.Match(raw,@"serialno=([A-Za-z0-9]{8,20})");
                if(serM.Success)sb.AppendLine("[+] Serial: "+serM.Groups[1].Value);
                sb.AppendLine("");
                if(Cancel){sb.AppendLine("[!] CANCELADO.");Q.Enqueue(sb.ToString());Done=true;return;}
                int total=0;
                total+=ReplaceExact(bytes,"esim.prop","000000000",sb);
                total+=ReplaceExact(bytes,"factory.prop","000000000000",sb);
                total+=ReplaceExact(bytes,"wv.keys","0000000",sb);
                total+=ReplaceExact(bytes,"mps_code.dat","000000000000_mps",sb);
                total+=ReplaceExact(bytes,"mep_mode","00000000",sb);
                if(Cancel){sb.AppendLine("[!] CANCELADO.");Q.Enqueue(sb.ToString());Done=true;return;}
                if(!Directory.Exists(outDir))Directory.CreateDirectory(outDir);
                string fn=Path.GetFileName(path);
                File.WriteAllBytes(Path.Combine(outDir,fn+".bak"),orig);
                long bsz=new FileInfo(Path.Combine(outDir,fn+".bak")).Length;
                if(bsz!=orig.Length){sb.AppendLine("[!] ERROR: Backup corrupto.");Q.Enqueue(sb.ToString());Done=true;return;}
                sb.AppendLine("[+] Backup OK: "+bsz+" bytes");
                var meta=new StringBuilder();
                meta.AppendLine("=== RNX TOOL PRO v2.3 - BACKUP META ===");
                meta.AppendLine("Fecha: "+DateTime.Now.ToString("dd/MM/yyyy HH:mm:ss")+"\nArchivo: "+fn+"\nTamano: "+orig.Length+" bytes\nSHA256: "+sha+"\nVariante: "+variant+"\neSIM: "+(esim?"SI":"NO")+"\nParches: "+total);
                File.WriteAllText(Path.Combine(outDir,fn+".bak.meta.txt"),meta.ToString(),Encoding.UTF8);
                File.WriteAllBytes(Path.Combine(outDir,fn),bytes);
                string[] origN={"esim.prop","factory.prop","wv.keys","mps_code.dat","mep_mode"};
                byte[] vf=File.ReadAllBytes(Path.Combine(outDir,fn));
                string vs=Encoding.GetEncoding(1252).GetString(vf);
                int cf=0; sb.AppendLine("[~] Post-parche:");
                foreach(string n in origN){if(!vs.Contains(n)){cf++;sb.AppendLine("    [OK] "+n+" eliminado");}else{sb.AppendLine("    [!!] "+n+" presente");}}
                string sha2=SHA256Hex(bytes);
                sb.AppendLine("[+] SHA256 nuevo: "+sha2.Substring(0,16)+"...");
                sb.AppendLine("[+] Parches: "+total+" | Backup: "+fn+".bak | Carpeta: "+outDir);
                sb.AppendLine("[OK] EFS EDITADO CORRECTAMENTE.");
            }catch(Exception ex){sb.AppendLine("[!] ERROR: "+ex.Message);}
            sb.AppendLine("[=] ============================");
            Q.Enqueue(sb.ToString()); Done=true;
        }));
    }
}
"@
}

if (-not ("PersistPatcher" -as [type])) {
Add-Type -Language CSharp -TypeDefinition @"
using System;
using System.IO;
using System.Text;
using System.Threading.Tasks;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Security.Cryptography;
public static class PersistPatcher {
    public static ConcurrentQueue<string> Q = new ConcurrentQueue<string>();
    public static volatile bool Done   = false;
    public static volatile bool Cancel = false;
    private static string SHA256Hex(byte[] d){using(var s=SHA256.Create()){return BitConverter.ToString(s.ComputeHash(d)).Replace("-","").ToLower();}}
    static uint   LE32(byte[] b,int o){return BitConverter.ToUInt32(b,o);}
    static ushort LE16(byte[] b,int o){return BitConverter.ToUInt16(b,o);}
    static long InodeOff(byte[] b,uint inode,uint ipg,uint isz,uint bsz,uint fdb){uint grp=(inode-1)/ipg;uint idx=(inode-1)%ipg;long gdt=(long)(fdb+1)*bsz+(long)grp*32;uint itBlk=LE32(b,(int)gdt+8);return(long)itBlk*bsz+(long)idx*isz;}
    static int[] InodeBlocks(byte[] b,long off,uint bsz){
        var bl=new List<int>();uint fl=LE32(b,(int)off+0x20);bool ext=(fl&0x80000)!=0;
        if(ext){int eh=(int)off+0x28;ushort en=LE16(b,eh+2);ushort dep=LE16(b,eh+6);
            if(dep==0){for(int e=0;e<en;e++){int eo=eh+12+e*12;ushort l=LE16(b,eo+4);uint st=LE32(b,eo+8);for(int k=0;k<l;k++)bl.Add((int)(st+k));}}
            else{for(int e=0;e<en;e++){int io=eh+12+e*12;uint lb=LE32(b,io+8);long lo=(long)lb*bsz;if(lo+12>b.Length)continue;ushort le=LE16(b,(int)lo+2);for(int i=0;i<le;i++){int lof=(int)lo+12+i*12;ushort ll=LE16(b,lof+4);uint ls=LE32(b,lof+8);for(int k=0;k<ll;k++)bl.Add((int)(ls+k));}}}
        }else{for(int i=0;i<12;i++){uint blk=LE32(b,(int)off+0x28+i*4);if(blk>0)bl.Add((int)blk);}}
        return bl.ToArray();
    }
    static int SearchDir(byte[] b,int bo,int bs,string name,out uint fi){
        byte[] nd=Encoding.ASCII.GetBytes(name);fi=0;int pos=bo;int end=bo+bs;
        while(pos<end-8){uint ino=LE32(b,pos);ushort rl=LE16(b,pos+4);byte nl=b[pos+6];
            if(rl<8)break;
            if(ino>0&&nl==nd.Length&&pos+8+nl<=end){bool m=true;for(int j=0;j<nl;j++){if(b[pos+8+j]!=nd[j]){m=false;break;}}if(m){fi=ino;return pos+8;}}
            pos+=rl;}
        return -1;
    }
    public static void Run(string path,string outDir){
        Done=false;Cancel=false;
        while(Q.Count>0){string x;Q.TryDequeue(out x);}
        Task.Run((System.Action)(()=>{
            var sb=new StringBuilder();
            try{
                byte[] orig=File.ReadAllBytes(path);byte[] bytes=(byte[])orig.Clone();
                sb.AppendLine("[+] Bytes: "+bytes.Length);
                string sha=SHA256Hex(orig);
                sb.AppendLine("[+] SHA256 original: "+sha.Substring(0,16)+"...");
                sb.AppendLine("[+] SHA256 completo: "+sha);
                if(orig.Length<512*1024){sb.AppendLine("[!] ABORTANDO: Muy pequeno. Min 512 KB.");Q.Enqueue(sb.ToString());Done=true;return;}
                if(orig.Length>128*1024*1024){sb.AppendLine("[!] ABORTANDO: Muy grande.");Q.Enqueue(sb.ToString());Done=true;return;}
                sb.AppendLine("[+] Tamano: OK ("+orig.Length/1024+" KB)");
                if(Cancel){sb.AppendLine("[!] CANCELADO.");Q.Enqueue(sb.ToString());Done=true;return;}
                int sbo=0x400;
                bool isExt4=bytes.Length>sbo+0x3A&&bytes[sbo+0x38]==0x53&&bytes[sbo+0x39]==0xEF;
                sb.AppendLine("[+] Filesystem: "+(isExt4?"ext4 (OK)":"no ext4"));
                if(!isExt4){sb.AppendLine("[!] No es ext4. Abortando.");Q.Enqueue(sb.ToString());Done=true;return;}
                uint bsz=(uint)(1024<<(int)LE32(bytes,sbo+0x18));
                uint ipg=LE32(bytes,sbo+0x28);uint isz=(uint)LE16(bytes,sbo+0x58);uint fdb=LE32(bytes,sbo+0x14);
                sb.AppendLine("[+] blockSize: "+bsz+" | inodesPerGroup: "+ipg);
                if(Cancel){sb.AppendLine("[!] CANCELADO.");Q.Enqueue(sb.ToString());Done=true;return;}
                long roff=InodeOff(bytes,2,ipg,isz,bsz,fdb);
                int[] rblks=InodeBlocks(bytes,roff,bsz);
                int fdsdOff=-1;uint fdsdIno=0;
                foreach(int blk in rblks){long bo=(long)blk*bsz;if(bo+bsz>bytes.Length)continue;uint fi=0;int r=SearchDir(bytes,(int)bo,(int)bsz,"fdsd",out fi);if(r>=0){fdsdOff=r;fdsdIno=fi;break;}}
                if(fdsdOff<0){sb.AppendLine("[!] fdsd no encontrado.");Q.Enqueue(sb.ToString());Done=true;return;}
                sb.AppendLine("[+] fdsd inode: "+fdsdIno);
                long fdoff=InodeOff(bytes,fdsdIno,ipg,isz,bsz,fdb);
                int[] fdblks=InodeBlocks(bytes,fdoff,bsz);
                int stOff=-1;uint stIno=0;
                foreach(int blk in fdblks){long bo=(long)blk*bsz;if(bo+bsz>bytes.Length)continue;uint si=0;int r=SearchDir(bytes,(int)bo,(int)bsz,"st",out si);if(r>=0){stOff=r;stIno=si;break;}}
                if(stOff<0){sb.AppendLine("[!] st no encontrado en fdsd.");Q.Enqueue(sb.ToString());Done=true;return;}
                if(Cancel){sb.AppendLine("[!] CANCELADO.");Q.Enqueue(sb.ToString());Done=true;return;}
                byte b0=bytes[stOff];byte b1=bytes[stOff+1];
                bytes[stOff]=(byte)'r';bytes[stOff+1]=(byte)'n';
                sb.AppendLine("    [OK] st -> rn @ 0x"+stOff.ToString("X8")+" inode="+stIno);
                if(!Directory.Exists(outDir))Directory.CreateDirectory(outDir);
                string fn=Path.GetFileName(path);
                File.WriteAllBytes(Path.Combine(outDir,fn+".bak"),orig);
                long bsz2=new FileInfo(Path.Combine(outDir,fn+".bak")).Length;
                if(bsz2!=orig.Length){sb.AppendLine("[!] ERROR: Backup corrupto.");Q.Enqueue(sb.ToString());Done=true;return;}
                sb.AppendLine("[+] Backup OK: "+bsz2+" bytes");
                File.WriteAllText(Path.Combine(outDir,fn+".bak.meta.txt"),"=== RNX TOOL PRO v2.3 ===\nFecha: "+DateTime.Now.ToString("dd/MM/yyyy HH:mm:ss")+"\nArchivo: "+fn+"\nSHA256: "+sha+"\nTipo: Persist ext4 Xiaomi\nOffset: 0x"+stOff.ToString("X8")+"\nCambio: st->rn inode="+stIno+"\n",Encoding.UTF8);
                File.WriteAllBytes(Path.Combine(outDir,fn),bytes);
                byte[] vf=File.ReadAllBytes(Path.Combine(outDir,fn));
                bool ok=vf[stOff]==(byte)'r'&&vf[stOff+1]==(byte)'n';
                sb.AppendLine("[~] Post-parche: "+(ok?"[OK] 'rn' confirmado":"[!!] No confirmado"));
                string sha2=SHA256Hex(bytes);
                sb.AppendLine("[+] SHA256 nuevo: "+sha2.Substring(0,16)+"...");
                sb.AppendLine("[+] Backup: "+fn+".bak | Modificado: "+fn+" | Carpeta: "+outDir);
                sb.AppendLine("[OK] PERSIST EDITADO CORRECTAMENTE.");
            }catch(Exception ex){sb.AppendLine("[!] ERROR: "+ex.Message);}
            sb.AppendLine("[=] ============================");
            Q.Enqueue(sb.ToString());Done=true;
        }));
    }
}
"@
}

if (-not ("ModemMiPatcher" -as [type])) {
Add-Type -Language CSharp -TypeDefinition @"
using System;
using System.IO;
using System.Text;
using System.Threading.Tasks;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Security.Cryptography;
public static class ModemMiPatcher {
    public static ConcurrentQueue<string> Q = new ConcurrentQueue<string>();
    public static volatile bool Done   = false;
    public static volatile bool Cancel = false;
    private static string SHA256Hex(byte[] d){using(var s=SHA256.Create()){return BitConverter.ToString(s.ComputeHash(d)).Replace("-","").ToLower();}}
    static ushort LE16(byte[] b,int o){return BitConverter.ToUInt16(b,o);}
    static uint   LE32(byte[] b,int o){return BitConverter.ToUInt32(b,o);}
    static int FindFat(byte[] img,StringBuilder sb){
        for(int sc=0;sc<Math.Min(img.Length,64*1024*1024);sc+=512){
            if(Cancel)return -1;
            if(sc+512>img.Length)break;
            if(img[sc+510]==0x55&&img[sc+511]==0xAA){int bps=LE16(img,sc+11);int spc=img[sc+13];
                if((bps==512||bps==1024||bps==2048||bps==4096)&&spc>0&&spc<=128){
                    string ft="";if(sc+62<=img.Length)ft=System.Text.Encoding.ASCII.GetString(img,sc+54,8).Trim();
                    sb.AppendLine("[+] FAT boot @ 0x"+sc.ToString("X8")+" tipo:'"+ft+"'");return sc;}}
        }
        return -1;
    }
    static int RenameCardapps(byte[] img,int fb,StringBuilder sb){
        int bps=LE16(img,fb+11);int spc=img[fb+13];int res=LE16(img,fb+14);
        int nf=img[fb+16];int rc=LE16(img,fb+17);int fsz16=LE16(img,fb+22);
        uint fsz32=LE32(img,fb+36);int fsz=(fsz16!=0)?fsz16:(int)fsz32;
        int cs=spc*bps;bool f32=(rc==0);
        sb.AppendLine("[+] FAT:"+(f32?"FAT32":"FAT16")+" BPS="+bps+" CS="+cs);
        long f1=fb+(long)res*bps;long ro=f1+(long)nf*fsz*bps;
        long da=f32?ro:ro+(long)rc*32;uint rc32=f32?LE32(img,fb+44):0;
        int total=0;
        byte[] cb=System.Text.Encoding.ASCII.GetBytes("CARDAPP");
        System.Action<long,int> scan=null;
        scan=(long boff,int bsz2)=>{
            for(int e=0;e<bsz2/32;e++){
                if(Cancel)return;
                long eo=boff+e*32L;if(eo+32>img.Length)break;
                byte b0=img[eo];if(b0==0x00)break;if(b0==0xE5)continue;
                byte at=img[eo+11];if(at==0x0F)continue;
                bool isc=true;for(int k=0;k<cb.Length;k++){if(img[eo+k]!=cb[k]){isc=false;break;}}
                if(!isc)continue;
                string n8=System.Text.Encoding.ASCII.GetString(img,(int)eo,8).TrimEnd();
                string e3=System.Text.Encoding.ASCII.GetString(img,(int)eo+8,3).TrimEnd();
                for(int k=0;k<8;k++)img[eo+k]=(byte)'0';
                for(int k=0;k<3;k++)img[eo+8+k]=(byte)'0';
                total++;sb.AppendLine("    [OK] '"+(e3.Length>0?n8+"."+e3:n8)+"' -> '00000000.000' @ 0x"+eo.ToString("X8"));
            }
        };
        long sro=ro;int srs=rc*32;
        if(f32){sro=da+(long)(rc32-2)*cs;srs=cs;}
        byte[] iname=System.Text.Encoding.ASCII.GetBytes("IMAGE   ");uint ic=0;
        for(int e=0;e<srs/32;e++){long eo=sro+e*32L;if(eo+32>img.Length)break;if(img[eo]==0x00)break;if(img[eo]==0xE5)continue;byte at=img[eo+11];if(at==0x0F)continue;if((at&0x10)==0)continue;bool nm=true;for(int k=0;k<8;k++){if(img[eo+k]!=iname[k]){nm=false;break;}}if(nm){ic=f32?(uint)((LE16(img,(int)eo+20)<<16)|LE16(img,(int)eo+26)):LE16(img,(int)eo+26);sb.AppendLine("[+] /image cluster="+ic);break;}}
        if(ic==0){scan(sro,srs);for(long off=da;off+cs<=img.Length&&!Cancel;off+=cs)scan(off,cs);}
        else{var vis=new HashSet<uint>();uint cl=ic;while(cl>=2&&!vis.Contains(cl)&&!Cancel){vis.Add(cl);long co=da+(long)(cl-2)*cs;if(co+cs>img.Length)break;scan(co,cs);long feo=f1+(f32?(long)cl*4:(long)cl*2);if(feo+(f32?4:2)>img.Length)break;uint nc=f32?(LE32(img,(int)feo)&0x0FFFFFFF):LE16(img,(int)feo);if(f32?nc>=0x0FFFFFF8u:nc>=0xFFF8u)break;cl=nc;}}
        sb.AppendLine("[+] CARDAPP renombrados: "+total);return total;
    }
    static void ProcessFile(string path,string outDir,StringBuilder sb){
        sb.AppendLine("[*] MODEM MI ACCOUNT: "+Path.GetFileName(path));
        if(!File.Exists(path)){sb.AppendLine("[!] No encontrado.");return;}
        byte[] orig=File.ReadAllBytes(path);byte[] bytes=(byte[])orig.Clone();
        string sha=SHA256Hex(orig);
        sb.AppendLine("[+] Bytes: "+bytes.Length+" | SHA256: "+sha.Substring(0,16)+"...");
        sb.AppendLine("[+] SHA256 completo: "+sha);
        if(orig.Length<1*1024*1024){sb.AppendLine("[!] ABORTANDO: Muy pequeno.");return;}
        if(Cancel){sb.AppendLine("[!] CANCELADO.");return;}
        int fb=FindFat(bytes,sb);
        if(Cancel){sb.AppendLine("[!] CANCELADO.");return;}
        if(fb<0){sb.AppendLine("[!] ABORTANDO: FAT boot sector no encontrado.");return;}
        int total=RenameCardapps(bytes,fb,sb);
        if(Cancel){sb.AppendLine("[!] CANCELADO.");return;}
        if(total==0){sb.AppendLine("[!] No se encontraron CARDAPP.");return;}
        if(!Directory.Exists(outDir))Directory.CreateDirectory(outDir);
        string fn=Path.GetFileName(path);
        File.WriteAllBytes(Path.Combine(outDir,fn+".bak"),orig);
        long bsz=new FileInfo(Path.Combine(outDir,fn+".bak")).Length;
        if(bsz!=orig.Length){sb.AppendLine("[!] ERROR: Backup corrupto.");return;}
        sb.AppendLine("[+] Backup OK: "+bsz+" bytes");
        File.WriteAllText(Path.Combine(outDir,fn+".bak.meta.txt"),"=== RNX TOOL PRO v2.3 ===\nFecha: "+DateTime.Now.ToString("dd/MM/yyyy HH:mm:ss")+"\nArchivo: "+fn+"\nSHA256: "+sha+"\nTipo: Modem FAT CARDAPP\nRenombrados: "+total+"\n",Encoding.UTF8);
        File.WriteAllBytes(Path.Combine(outDir,fn),bytes);
        byte[] vf=File.ReadAllBytes(Path.Combine(outDir,fn));bool any=false;
        byte[] chk=System.Text.Encoding.ASCII.GetBytes("CARDAPP");
        for(int i=0;i<=vf.Length-chk.Length;i++){bool m=true;for(int j=0;j<chk.Length;j++){if(vf[i+j]!=chk[j]){m=false;break;}}if(m){any=true;break;}}
        string sha2=SHA256Hex(bytes);
        sb.AppendLine("[~] Post-parche: "+(any?"[!!] CARDAPP aun presentes":"[OK] Sin CARDAPP confirmado"));
        sb.AppendLine("[+] SHA256 nuevo: "+sha2.Substring(0,16)+"...");
        sb.AppendLine("[+] Backup: "+fn+".bak | Modificado: "+fn+" | Carpeta: "+outDir);
        sb.AppendLine("[OK] MODEM MI ACCOUNT EDITADO.");
    }
    public static void Run(string[] paths,string outDir){
        Done=false;Cancel=false;
        while(Q.Count>0){string x;Q.TryDequeue(out x);}
        Task.Run((System.Action)(()=>{
            var sb=new StringBuilder();
            try{
                sb.AppendLine("[*] MODEM MI ACCOUNT - "+paths.Length+" archivo(s)");
                for(int f=0;f<paths.Length&&!Cancel;f++){
                    sb.AppendLine("[*] --- Archivo "+(f+1)+" de "+paths.Length+" ---");
                    ProcessFile(paths[f],Path.Combine(outDir,"modem_"+(f+1)),sb);
                    sb.AppendLine("");
                }
                if(Cancel)sb.AppendLine("[!] CANCELADO por el usuario.");
            }catch(Exception ex){sb.AppendLine("[!] ERROR: "+ex.Message);}
            sb.AppendLine("[=] ============================");
            Q.Enqueue(sb.ToString());Done=true;
        }));
    }
}
"@
}

if (-not ("MiscMotoPatcher" -as [type])) {
Add-Type -Language CSharp -TypeDefinition @"
using System;
using System.IO;
using System.Text;
using System.Threading.Tasks;
using System.Collections.Concurrent;
using System.Security.Cryptography;
public static class MiscMotoPatcher {
    public static ConcurrentQueue<string> Q = new ConcurrentQueue<string>();
    public static volatile bool Done   = false;
    public static volatile bool Cancel = false;
    private static string SHA256Hex(byte[] d){using(var s=SHA256.Create()){return BitConverter.ToString(s.ComputeHash(d)).Replace("-","").ToLower();}}
    public static void Run(string path,string outDir){
        Done=false;Cancel=false;
        while(Q.Count>0){string x;Q.TryDequeue(out x);}
        Task.Run((System.Action)(()=>{
            var sb=new StringBuilder();
            try{
                sb.AppendLine("[*] ACTIVAR RESET / MISC MOTOROLA");
                byte[] orig=File.ReadAllBytes(path);byte[] bytes=(byte[])orig.Clone();
                string sha=SHA256Hex(orig);
                sb.AppendLine("[+] Bytes: "+bytes.Length+" | SHA256: "+sha.Substring(0,16)+"...");
                sb.AppendLine("[+] SHA256 completo: "+sha);
                if(orig.Length<4096){sb.AppendLine("[!] ABORTANDO: Muy pequeno.");Q.Enqueue(sb.ToString());Done=true;return;}
                if(Cancel){sb.AppendLine("[!] CANCELADO.");Q.Enqueue(sb.ToString());Done=true;return;}
                byte[] cmd=Encoding.ASCII.GetBytes("boot-recovery");
                for(int i=0;i<64;i++)bytes[i]=0;
                for(int i=0;i<cmd.Length;i++)bytes[i]=cmd[i];
                sb.AppendLine("[+] 0x00: 'boot-recovery' escrito");
                for(int i=64;i<128;i++)bytes[i]=0;sb.AppendLine("[+] 0x40: status limpiado");
                byte[] rec=Encoding.ASCII.GetBytes("--wipe_data\n");
                for(int i=128;i<256;i++)bytes[i]=0;
                for(int i=0;i<rec.Length;i++)bytes[128+i]=rec[i];
                sb.AppendLine("[+] 0x80: '--wipe_data' escrito");
                if(!Directory.Exists(outDir))Directory.CreateDirectory(outDir);
                string fn=Path.GetFileName(path);
                File.WriteAllBytes(Path.Combine(outDir,fn+".bak"),orig);
                long bsz=new FileInfo(Path.Combine(outDir,fn+".bak")).Length;
                if(bsz!=orig.Length){sb.AppendLine("[!] ERROR: Backup corrupto.");Q.Enqueue(sb.ToString());Done=true;return;}
                sb.AppendLine("[+] Backup OK: "+bsz+" bytes");
                File.WriteAllText(Path.Combine(outDir,fn+".bak.meta.txt"),"=== RNX TOOL PRO v2.3 ===\nFecha: "+DateTime.Now.ToString("dd/MM/yyyy HH:mm:ss")+"\nArchivo: "+fn+"\nSHA256: "+sha+"\nTipo: Misc Motorola BCB\n",Encoding.UTF8);
                File.WriteAllBytes(Path.Combine(outDir,fn),bytes);
                byte[] vf=File.ReadAllBytes(Path.Combine(outDir,fn));
                bool ok=Encoding.ASCII.GetString(vf,0,Math.Min(64,vf.Length)).StartsWith("boot-recovery");
                string sha2=SHA256Hex(bytes);
                sb.AppendLine("[~] Post-parche: "+(ok?"[OK] 'boot-recovery' confirmado":"[!!] No confirmado"));
                sb.AppendLine("[+] SHA256 nuevo: "+sha2.Substring(0,16)+"...");
                sb.AppendLine("[+] Backup: "+fn+".bak | Modificado: "+fn+" | Carpeta: "+outDir);
                sb.AppendLine("[OK] MISC MOTOROLA EDITADO.");
            }catch(Exception ex){sb.AppendLine("[!] ERROR: "+ex.Message);}
            sb.AppendLine("[=] ============================");
            Q.Enqueue(sb.ToString());Done=true;
        }));
    }
}
"@
}

if (-not ("EfsSamsungSnPatcher" -as [type])) {
Add-Type -Language CSharp -TypeDefinition @"
using System;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Security.Cryptography;
public static class EfsSamsungSnPatcher {
    public static ConcurrentQueue<string> Q  = new ConcurrentQueue<string>();
    public static volatile bool Done   = false;
    public static volatile bool Cancel = false;
    private static string SHA256Hex(byte[] d){using(var s=SHA256.Create()){return BitConverter.ToString(s.ComputeHash(d)).Replace("-","").ToLower();}}
    public static string[] FindSerials(byte[] data){
        string text=Encoding.UTF8.GetString(data);
        var ms=Regex.Matches(text,"\"serialNumber\":\"([A-Za-z0-9]+)\"");
        var list=new List<string>();
        foreach(Match m in ms){string v=m.Groups[1].Value;if(!list.Contains(v))list.Add(v);}
        return list.ToArray();
    }
    public static bool ValidateEFS(byte[] data){
        return Encoding.UTF8.GetString(data).Contains("\"serialNumber\"");
    }
    public static void Run(string path,string outDir,string newSN){
        Done=false;Cancel=false;
        while(Q.Count>0){string x;Q.TryDequeue(out x);}
        Task.Run((System.Action)(()=>{
            var sb=new StringBuilder();
            try{
                sb.AppendLine("[*] ===== CAMBIAR SN - EFS SAMSUNG =====");
                byte[] orig=File.ReadAllBytes(path);
                string sha=SHA256Hex(orig);
                sb.AppendLine("[+] Bytes: "+orig.Length+" | SHA256: "+sha.Substring(0,16)+"...");
                sb.AppendLine("[+] SHA256 completo: "+sha);
                if(orig.Length<512){sb.AppendLine("[!] ABORTANDO: Muy pequeno.");Q.Enqueue(sb.ToString());Done=true;return;}
                string text=Encoding.UTF8.GetString(orig);
                if(!text.Contains("\"serialNumber\"")){sb.AppendLine("[!] ABORTANDO: No es EFS Samsung JSON.");Q.Enqueue(sb.ToString());Done=true;return;}
                sb.AppendLine("[+] EFS valido: serialNumber detectado");
                string pat="\"serialNumber\":\"([A-Za-z0-9]+)\"";
                var mOrig=Regex.Matches(text,pat);
                sb.AppendLine("[+] SN encontrados: "+mOrig.Count);
                foreach(Match m in mOrig)sb.AppendLine("    - "+m.Groups[1].Value);
                if(mOrig.Count==0){sb.AppendLine("[!] ABORTANDO: Sin serialNumber.");Q.Enqueue(sb.ToString());Done=true;return;}
                if(newSN.Length<6||newSN.Length>20){sb.AppendLine("[!] ABORTANDO: SN invalido (largo="+newSN.Length+").");Q.Enqueue(sb.ToString());Done=true;return;}
                sb.AppendLine("[+] Nuevo SN: "+newSN);
                if(Cancel){sb.AppendLine("[!] CANCELADO.");Q.Enqueue(sb.ToString());Done=true;return;}
                string newText=text;int replaced=0;var seen=new List<string>();
                foreach(Match m in mOrig){
                    if(Cancel)break;
                    string ov=m.Groups[1].Value;string of2="\"serialNumber\":\""+ov+"\"";string nf="\"serialNumber\":\""+newSN+"\"";
                    if(seen.Contains(ov))continue;seen.Add(ov);
                    int idx=0;
                    while((idx=newText.IndexOf(of2,idx,StringComparison.Ordinal))>=0){
                        sb.AppendLine("[~] "+ov+" -> "+newSN+" @ "+idx);
                        newText=newText.Remove(idx,of2.Length).Insert(idx,nf);replaced++;idx+=nf.Length;
                    }
                }
                if(Cancel){sb.AppendLine("[!] CANCELADO.");Q.Enqueue(sb.ToString());Done=true;return;}
                sb.AppendLine("[+] Reemplazos: "+replaced);
                byte[] patched=Encoding.UTF8.GetBytes(newText);
                if(patched.Length!=orig.Length)sb.AppendLine("[~] AVISO tamano: "+orig.Length+" -> "+patched.Length);
                if(!Directory.Exists(outDir))Directory.CreateDirectory(outDir);
                string fn=Path.GetFileName(path);
                File.WriteAllBytes(Path.Combine(outDir,fn+".bak"),orig);
                long bsz=new FileInfo(Path.Combine(outDir,fn+".bak")).Length;
                if(bsz!=orig.Length){sb.AppendLine("[!] ERROR: Backup corrupto.");Q.Enqueue(sb.ToString());Done=true;return;}
                sb.AppendLine("[+] Backup OK: "+bsz+" bytes");
                File.WriteAllText(Path.Combine(outDir,fn+".bak.meta.txt"),"=== RNX TOOL PRO v2.3 ===\nFecha: "+DateTime.Now.ToString("dd/MM/yyyy HH:mm:ss")+"\nArchivo: "+fn+"\nSHA256: "+sha+"\nTipo: EFS Samsung SN JSON\nSN nuevo: "+newSN+"\nReemplazos: "+replaced+"\n",Encoding.UTF8);
                File.WriteAllBytes(Path.Combine(outDir,fn),patched);
                byte[] vf=File.ReadAllBytes(Path.Combine(outDir,fn));
                string vt=Encoding.UTF8.GetString(vf);
                var mNew=Regex.Matches(vt,pat);int cf=0;
                sb.AppendLine("[~] Post-parche:");
                foreach(Match m in mNew){string v=m.Groups[1].Value;if(v==newSN){cf++;sb.AppendLine("    [OK] \""+v+"\" confirmado");}else{sb.AppendLine("    [!!] \""+v+"\" inesperado");}}
                sb.AppendLine("[+] Post-parche: "+cf+"/"+mNew.Count+(cf==mNew.Count?" TODOS CONFIRMADOS":" (revisar)"));
                string sha2=SHA256Hex(patched);
                sb.AppendLine("[+] SHA256 nuevo: "+sha2.Substring(0,16)+"...");
                sb.AppendLine("[+] SHA256 completo: "+sha2);
                sb.AppendLine("[+] Reemplazos: "+replaced+" | Backup: "+fn+".bak | Carpeta: "+outDir);
                sb.AppendLine("[OK] SN CAMBIADO CORRECTAMENTE.");
            }catch(Exception ex){sb.AppendLine("[!] ERROR: "+ex.Message+" | "+ex.StackTrace);}
            sb.AppendLine("[=] ============================");
            Q.Enqueue(sb.ToString());Done=true;
        }));
    }
}
"@
}