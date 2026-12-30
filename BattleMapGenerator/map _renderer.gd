@tool
extends SubViewport
class_name TerrainRenderer

@export var approx_chunk_size: Vector2i = Vector2i(500, 500)

func render_chunks(real_size: Vector2) -> ChunksData:
	var chunk_count:Vector2i = Vector2i(real_size) / approx_chunk_size
	
	var render_chunk:Vector2 = real_size / Vector2(chunk_count)
	size = real_size
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw

	var im: Image = get_texture().get_image()

	var cell: Image
	var chunks_data := ChunksData.new()
	for y in chunk_count.y:
		for x in chunk_count.x:
			cell = im.get_region(Rect2i(Vector2i(x * render_chunk.x, y * render_chunk.y), render_chunk))
			chunks_data.texs.append(ImageTexture.create_from_image(cell))
			chunks_data.pts.append(Vector2(x, y) * render_chunk)

	return chunks_data
