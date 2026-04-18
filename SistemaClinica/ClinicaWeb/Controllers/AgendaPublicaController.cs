using ClinicaData.Contrato;
using ClinicaEntidades;
using ClinicaWeb.Models.DTOs;
using Microsoft.AspNetCore.Mvc;

namespace ClinicaWeb.Controllers
{
    public class AgendaPublicaController : Controller
    {
        private readonly IAgendaPublicaRepositorio _repositorio;
        public AgendaPublicaController(IAgendaPublicaRepositorio repositorio)
        {
            _repositorio = repositorio;
        }

        public IActionResult Index(int idTenant)
        {
            ViewBag.IdTenant = idTenant;
            return View();
        }

        [HttpGet]
        public async Task<IActionResult> ListaEspecialidades(int idTenant)
        {
            var lista = await _repositorio.ListaEspecialidades(idTenant);
            return StatusCode(StatusCodes.Status200OK, new { data = lista });
        }

        [HttpGet]
        public async Task<IActionResult> ListaDoctores(int idEspecialidad, int idTenant)
        {
            var lista = await _repositorio.ListaDoctoresPorEspecialidad(idEspecialidad, idTenant);
            return StatusCode(StatusCodes.Status200OK, new { data = lista });
        }

        [HttpGet]
        public async Task<IActionResult> ListaHorario(int idDoctor)
        {
            var lista = await _repositorio.ListaHorarioDetalle(idDoctor);
            return StatusCode(StatusCodes.Status200OK, new { data = lista });
        }

        [HttpGet]
        public async Task<IActionResult> BuscarPaciente(string cedula, int idTenant)
        {
            var paciente = await _repositorio.BuscarPacientePorCedula(cedula, idTenant);
            return StatusCode(StatusCodes.Status200OK, new { data = paciente });
        }

        [HttpPost]
        public async Task<IActionResult> Reservar([FromBody] VMAgendaPublicaReserva modelo)
        {
            var (idUsuario, _) = await _repositorio.CrearObtenerPaciente(
                modelo.Cedula, modelo.Nombre, modelo.Apellido, modelo.Correo, modelo.IdTenant);

            if (idUsuario == 0)
                return StatusCode(StatusCodes.Status200OK, new { data = "Error al identificar el paciente" });

            var cita = new Cita
            {
                Usuario = new Usuario { IdUsuario = idUsuario },
                DoctorHorarioDetalle = new DoctorHorarioDetalle { IdDoctorHorarioDetalle = modelo.IdDoctorHorarioDetalle },
                EstadoCita = new EstadoCita { IdEstadoCita = 1 },
                FechaCita = modelo.FechaCita,
                IdTenant = modelo.IdTenant
            };

            string resultado = await _repositorio.GuardarCita(cita);
            return StatusCode(StatusCodes.Status200OK, new { data = resultado });
        }
    }
}
