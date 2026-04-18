using ClinicaData.Contrato;
using ClinicaEntidades;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace ClinicaWeb.Controllers
{
    [Authorize]
    public class DoctorHorarioController : Controller
    {
        private readonly IDoctorRepositorio _repositorio;
        public DoctorHorarioController(IDoctorRepositorio repositorio)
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
            List<DoctorHorario> lista = await _repositorio.ListaDoctorHorario(GetIdTenant());
            return StatusCode(StatusCodes.Status200OK, new { data = lista });
        }

        [HttpPost]
        public async Task<IActionResult> Guardar([FromBody] DoctorHorario objeto)
        {
            objeto.IdTenant = GetIdTenant();
            string respuesta = await _repositorio.RegistrarHorario(objeto);
            return StatusCode(StatusCodes.Status200OK, new { data = respuesta });
        }

        [HttpDelete]
        public async Task<IActionResult> Eliminar(int Id)
        {
            string respuesta = await _repositorio.EliminarHorario(Id, GetIdTenant());
            return StatusCode(StatusCodes.Status200OK, new { data = respuesta });
        }
    }
}
