using LICORIX_PROYECT.Data.Interfaces;
using LICORIX_PROYECT.Models;
using LICORIX_PROYECT.Models.ViewModels;
using Microsoft.AspNetCore.Mvc;

namespace LICORIX_PROYECT.Controllers;

public class CatalogoController : Controller
{
    private readonly IProductoRepositorio _productos;
    private readonly ICategoriaRepositorio _categorias;

    public CatalogoController(IProductoRepositorio productos, ICategoriaRepositorio categorias)
    {
        _productos = productos;
        _categorias = categorias;
    }

    public IActionResult Index(int? idCategoria, string? texto, string? ordenar, decimal? precioMin, decimal? precioMax)
    {
        List<Producto> productos = idCategoria.HasValue
            ? _productos.ListarPorCategoria(idCategoria.Value)
            : (string.IsNullOrWhiteSpace(texto)
                ? _productos.Listar()
                : _productos.BuscarPorTexto(texto));

        // Filtrar solo productos activos
        productos = productos.Where(p => p.Estado).ToList();

        // Orden
        productos = ordenar switch
        {
            "precio-asc" => productos.OrderBy(p => p.Precio).ToList(),
            "precio-desc" => productos.OrderByDescending(p => p.Precio).ToList(),
            _ => productos.OrderBy(p => p.Nombre).ToList()
        };

        // Filtro de precio (cliente)
        if (precioMin.HasValue) productos = productos.Where(p => p.Precio >= precioMin.Value).ToList();
        if (precioMax.HasValue) productos = productos.Where(p => p.Precio <= precioMax.Value).ToList();

        var vm = new CatalogoViewModel
        {
            Productos = productos,
            Categorias = _categorias.Listar(),
            IdCategoriaSeleccionada = idCategoria,
            TextoBusqueda = texto,
            Orden = ordenar ?? "nombre",
            PrecioMin = precioMin,
            PrecioMax = precioMax
        };
        return View("~/Views/catalogo_licorix_es/catalogo.cshtml", vm);
    }

    [HttpGet]
    public IActionResult Buscar(string texto)
    {
        return RedirectToAction(nameof(Index), new { texto });
    }
}