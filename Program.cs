using LICORIX_PROYECT.Data;
using LICORIX_PROYECT.Data.Interfaces;
using LICORIX_PROYECT.Services;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container.
builder.Services.AddControllersWithViews();

// 1. Inyección de la conexión central a la base de datos
builder.Services.AddSingleton<ConexionBD>();

// 2. Registro de Repositorios (Inyección de dependencias para la capa de datos)
builder.Services.AddScoped<ICategoriaRepositorio, CategoriaRepositorio>();
builder.Services.AddScoped<IMarcaRepositorio, MarcaRepositorio>();
builder.Services.AddScoped<IProductoRepositorio, ProductoRepositorio>();
builder.Services.AddScoped<IPromocionRepositorio, PromocionRepositorio>();
builder.Services.AddScoped<IRolRepositorio, RolRepositorio>();
builder.Services.AddScoped<IUsuarioRepositorio, UsuarioRepositorio>();

// 3. Sesión: almacena carrito y usuario autenticado
builder.Services.AddHttpContextAccessor();
builder.Services.AddDistributedMemoryCache();
builder.Services.AddSession(o =>
{
    o.IdleTimeout = TimeSpan.FromHours(2);
    o.Cookie.Name = "Licorix.Session";
    o.Cookie.HttpOnly = true;
    o.Cookie.IsEssential = true;
});

// 4. Servicios de sesión (carrito + usuario)
builder.Services.AddScoped<CarritoSesion>();
builder.Services.AddScoped<SesionUsuario>();

// 5. HttpClient con nombre para consumir el Web API interno (Patrón del usuario)
builder.Services.AddHttpClient("api", c =>
{
    c.BaseAddress = new Uri("https://localhost:7xxx/");   // se reescribe en runtime
});

// Variable de entorno que sobreescribe la base address del HttpClient "api"
// (en Program.cs no tenemos acceso a la URL final del puerto, así que la clase
// ClienteController la resuelve con Request.Scheme + Host en runtime).
var app = builder.Build();

// Configure the HTTP request pipeline.
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

// 6. Middleware de sesión (debe ir antes de UseRouting)
app.UseSession();

// 7. Enrutamiento y Autorización
app.UseRouting();
app.UseAuthorization();

// 8. Mapeo de Controladores y Vistas
app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

app.Run();