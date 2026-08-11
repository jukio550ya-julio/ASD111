using LICORIX_PROYECT.Data.Interfaces;
using LICORIX_PROYECT.Models.ViewModels;
using Microsoft.AspNetCore.Mvc;

namespace LICORIX_PROYECT.Controllers;

public class InicioController : Controller
{
    private readonly IProductoRepositorio _productos;
    private readonly ICategoriaRepositorio _categorias;

    public InicioController(IProductoRepositorio productos, ICategoriaRepositorio categorias)
    {
        _productos = productos;
        _categorias = categorias;
    }

    public IActionResult Index()
    {
        var vm = new InicioViewModel
        {
            Destacados = _productos.ListarDestacados().Take(4).ToList(),
            NuevosIngresos = _productos.ListarNuevosIngresos().Take(4).ToList(),
            Categorias = _categorias.Listar()
        };
        return View("~/Views/inicio_licorix_es/inicio.cshtml", vm);
    }
}