using ClinicaData.Contrato;
using ClinicaEntidades;
using ClinicaEntidades.DTO;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace ClinicaWeb.Controllers
{
    public class CitasController : Controller
    {
        private readonly IDoctorRepositorio _repositorio;
        private readonly ICitaRepositorio _repositorioCita;

        public CitasController(IDoctorRepositorio repositorio, ICitaRepositorio repositorioCita)
        {
            _repositorio = repositorio;
            _repositorioCita = repositorioCita;
        }

        private int GetIdTenant() =>
            int.Parse(User.Claims.FirstOrDefault(c => c.Type == "IdTenant")?.Value ?? "0");

        private int GetIdUsuario() =>
            int.Parse(User.Claims.FirstOrDefault(c => c.Type == ClaimTypes.NameIdentifier)?.Value ?? "0");

        [Authorize(Roles = "Paciente")]
        public IActionResult Index() => View();

        [Authorize(Roles = "Paciente")]
        public IActionResult NuevaCita() => View();

        [Authorize(Roles = "Doctor")]
        public IActionResult CitasAsignadas() => View();

        [HttpGet]
        public async Task<IActionResult> ListaDoctorHorarioDetalle(int Id)
        {
            List<FechaAtencionDTO> lista = await _repositorio.ListaDoctorHorarioDetalle(Id);
            return StatusCode(StatusCodes.Status200OK, new { data = lista });
        }

        [HttpPost]
        public async Task<IActionResult> Guardar([FromBody] Cita objeto)
        {
            objeto.Usuario = new Usuario { IdUsuario = GetIdUsuario() };
            objeto.IdTenant = GetIdTenant();
            string respuesta = await _repositorioCita.Guardar(objeto);
            return StatusCode(StatusCodes.Status200OK, new { data = respuesta });
        }

        [HttpGet]
        public async Task<IActionResult> ListaCitasPendiente()
        {
            List<Cita> lista = await _repositorioCita.ListaCitasPendiente(GetIdUsuario(), GetIdTenant());
            return StatusCode(StatusCodes.Status200OK, new { data = lista });
        }

        [HttpDelete]
        public async Task<IActionResult> Cancelar(int Id)
        {
            string respuesta = await _repositorioCita.Cancelar(Id, GetIdTenant());
            return StatusCode(StatusCodes.Status200OK, new { data = respuesta });
        }
    }
}
