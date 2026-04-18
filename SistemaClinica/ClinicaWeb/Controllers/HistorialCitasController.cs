using ClinicaData.Contrato;
using ClinicaEntidades;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace ClinicaWeb.Controllers
{
    [Authorize]
    public class HistorialCitasController : Controller
    {
        private readonly ICitaRepositorio _repositorioCita;
        public HistorialCitasController(ICitaRepositorio repositorioCita)
        {
            _repositorioCita = repositorioCita;
        }

        private int GetIdTenant() =>
            int.Parse(User.Claims.FirstOrDefault(c => c.Type == "IdTenant")?.Value ?? "0");

        [Authorize(Roles = "Paciente")]
        public IActionResult Index() => View();

        [HttpGet]
        public async Task<IActionResult> ListaHistorialCitas()
        {
            string idUsuario = User.Claims.FirstOrDefault(c => c.Type == ClaimTypes.NameIdentifier)?.Value ?? "0";
            List<Cita> lista = await _repositorioCita.ListaHistorialCitas(int.Parse(idUsuario), GetIdTenant());
            return StatusCode(StatusCodes.Status200OK, new { data = lista });
        }
    }
}
