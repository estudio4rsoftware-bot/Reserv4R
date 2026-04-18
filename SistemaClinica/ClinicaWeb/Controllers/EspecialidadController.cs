using ClinicaData.Contrato;
using ClinicaEntidades;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace ClinicaWeb.Controllers
{
    [Authorize]
    public class EspecialidadController : Controller
    {
        private readonly IEspecialidadRepositorio _repositorio;
        public EspecialidadController(IEspecialidadRepositorio repositorio)
        {
            _repositorio = repositorio;
        }

        private int GetIdTenant() =>
            int.Parse(User.Claims.FirstOrDefault(c => c.Type == "IdTenant")?.Value ?? "0");

        [Authorize(Roles = "Administrador")]
        public IActionResult Index() => View();

        [HttpGet]
        public async Task<IActionResult> Lista()
        {
            List<Especialidad> lista = await _repositorio.Lista(GetIdTenant());
            return StatusCode(StatusCodes.Status200OK, new { data = lista });
        }

        [HttpPost]
        public async Task<IActionResult> Guardar([FromBody] Especialidad objeto)
        {
            objeto.IdTenant = GetIdTenant();
            string respuesta = await _repositorio.Guardar(objeto);
            return StatusCode(StatusCodes.Status200OK, new { data = respuesta });
        }

        [HttpPut]
        public async Task<IActionResult> Editar([FromBody] Especialidad objeto)
        {
            objeto.IdTenant = GetIdTenant();
            string respuesta = await _repositorio.Editar(objeto);
            return StatusCode(StatusCodes.Status200OK, new { data = respuesta });
        }

        [HttpDelete]
        public async Task<IActionResult> Eliminar(int Id)
        {
            int respuesta = await _repositorio.Eliminar(Id, GetIdTenant());
            return StatusCode(StatusCodes.Status200OK, new { data = respuesta });
        }
    }
}
