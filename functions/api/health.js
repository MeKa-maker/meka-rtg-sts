export async function onRequestGet(context) {
  try {

    const result = await context.env.DB
      .prepare("SELECT COUNT(*) AS total FROM engine_types")
      .first();

    return Response.json({
      success: true,
      service: "MEKA API",
      database: "CONNECTED",
      engine_types: result.total
    });

  } catch (error) {

    return Response.json({
      success: false,
      error: error.message
    }, {
      status: 500
    });

  }
}
