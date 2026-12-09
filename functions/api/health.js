export async function onRequestGet(context) {

    return Response.json({
        success: true,
        service: "MEKA API",
        version: "V1",
        message: "Backend operational"
    });

}
