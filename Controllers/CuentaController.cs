using LICORIX_PROYECT.Data.Interfaces;
using LICORIX_PROYECT.Models;
using LICORIX_PROYECT.Models.ViewModels;
using LICORIX_PROYECT.Services;
using Microsoft.AspNetCore.Mvc;

namespace LICORIX_PROYECT.Controllers;

public class CuentaController : Controller
{
    private readonly IUsuarioRepositorio _usuarios;
    private readonly SesionUsuario _sesion;

    public CuentaController(IUsuarioRepositorio usuarios, SesionUsuario sesion)
    {
        _usuarios = usuarios;
        _sesion = sesion;
    }

    [HttpGet]
    public IActionResult Login(string? returnUrl = null)
    {
        if (_sesion.EstaAutenticado) return RedirectToAction("Index", "Inicio");
        return View(new LoginViewModel { ReturnUrl = returnUrl });
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public IActionResult Login(LoginViewModel vm)
    {
        if (!ModelState.IsValid) return View(vm);

        var usuario = _usuarios.ValidarLogin(vm.Correo.Trim(), vm.Contrasena);
        if (usuario == null)
        {
            vm.MensajeError = "Correo o contraseña incorrectos.";
            return View(vm);
        }

        _sesion.Iniciar(usuario);

        if (!string.IsNullOrEmpty(vm.ReturnUrl) && Url.IsLocalUrl(vm.ReturnUrl))
            return Redirect(vm.ReturnUrl);

        return RedirectToAction("Index", "Inicio");
    }

    [HttpGet]
    public IActionResult Registro() => View(new RegistroViewModel());

    [HttpPost]
    [ValidateAntiForgeryToken]
    public IActionResult Registro(RegistroViewModel vm)
    {
        if (!ModelState.IsValid) return View(vm);

        if (_usuarios.ExisteCorreo(vm.Correo.Trim()))
        {
            vm.MensajeError = "Ya existe una cuenta registrada con ese correo.";
            return View(vm);
        }

        var nuevo = new Usuario
        {
            Nombres = vm.Nombres.Trim(),
            Apellidos = vm.Apellidos.Trim(),
            Correo = vm.Correo.Trim(),
            Contrasena = vm.Contrasena, // Demo: en producción, hashear con BCrypt
            Telefono = vm.Telefono,
            Direccion = vm.Direccion,
            IdRol = 2 // Cliente
        };
        _usuarios.Insertar(nuevo);

        TempData["Exito"] = "Cuenta creada correctamente. Ya puedes iniciar sesión.";
        return RedirectToAction(nameof(Login));
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public IActionResult Logout()
    {
        _sesion.Cerrar();
        TempData["Exito"] = "Sesión cerrada.";
        return RedirectToAction(nameof(Login));
    }
}