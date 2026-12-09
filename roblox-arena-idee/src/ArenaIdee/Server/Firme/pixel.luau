-- PIXEL (stella S, transform): diventi il piccolo eroe a 8 bit difficilissimo da colpire, come sempre. In
-- piu' sopra il nemico compare il SECCHIELLO DEL RIEMPIMENTO dei programmi di disegno, tutto a quadretti:
-- "CLIC!", si inclina e versa. Sotto il nemico il colore si allarga a scalini, una fila di quadrati dopo
-- l'altra, a forma di rombo (la macchia di colore e' l'avviso): "RIEMPI...". Quando e' tutto pieno, "TUTTO
-- PIENO!", i quadrati saltano su uno dopo l'altro dal centro in fuori e lo lanciano in aria, poi si
-- sparpagliano in pixel: "PLIN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = {
		Color3.fromRGB(80, 220, 90),
		Color3.fromRGB(150, 255, 120),
		Color3.fromRGB(60, 170, 255),
		Color3.fromRGB(255, 220, 70),
	}
	local TILE = 2
	local RINGS = 3

	local function fill(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or COLS[1]
		local c2 = item.colors[2] or COLS[2]
		local c = G.fxColor(item.fx, c1)
		local L = 2.9
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = d:Cross(UP).Unit
		-- secchiello a quadretti sopra il nemico
		local B = P + UP * 9 - d * 1.5
		local bodyCF = CFrame.lookAt(B, B + d)
		local bucket = S.part({ size = Vector3.new(2.4, 2.4, 2.4), color = Color3.fromRGB(200, 200, 210), life = L, cf = bodyCF })
		local rim = S.part({ size = Vector3.new(2.8, 0.5, 2.8), color = c1, neon = true, life = L, cf = bodyCF * CFrame.new(0, 1.3, 0) })
		local handle = S.part({ size = Vector3.new(0.4, 1.6, 0.4), color = Color3.fromRGB(60, 60, 70), life = L, cf = bodyCF * CFrame.new(0, 2.2, 0) })
		local stream = S.part({ size = Vector3.new(0.8, 0.1, 0.8), color = c1, neon = true, transp = 1, life = L })
		S.say(bucket, "CLIC!", c1, 0.5)
		S.anim(0.3, function(a)
			local tilt = CFrame.Angles(-a * 1.9, 0, 0)
			bucket.CFrame = bodyCF * tilt
			rim.CFrame = bodyCF * tilt * CFrame.new(0, 1.3, 0)
			handle.CFrame = bodyCF * tilt * CFrame.new(0, 2.2, 0)
		end, function()
			local top = rim.Position
			stream.Transparency = 0.1
			stream.Size = Vector3.new(0.8, (top - P).Magnitude, 0.8)
			stream.CFrame = CFrame.new((top + P) / 2)
		end)
		-- il colore si allarga a rombo, un anello di quadrati alla volta
		local tiles = {}
		for r = 0, RINGS do
			G.after(0.35 + r * 0.13, function()
				if not u.alive then
					return
				end
				for i = -r, r do
					local j = r - math.abs(i)
					local list = (j == 0) and { 0 } or { j, -j }
					for _, jj in ipairs(list) do
						local q = P + d * (i * TILE) + sd * (jj * TILE) + UP * 0.15
						local col = ((i + jj) % 2 == 0) and c1 or c2
						local t = S.part({ size = Vector3.new(TILE - 0.1, 0.3, TILE - 0.1), color = col, neon = true, life = L - 0.35 - r * 0.13, cf = CFrame.lookAt(q, q + d) })
						tiles[#tiles + 1] = { p = t, q = q, r = r }
					end
				end
				if r == 0 then
					S.say(P + UP * 6, "RIEMPI...", c2, 0.7)
				end
			end, "pixel riempi")
		end
		G.after(0.3, function()
			S.warn(P, TILE * RINGS + 1, 1.1, c)
		end, "pixel avviso")
		G.after(1.4, function()
			if not u.alive then
				return
			end
			stream.Transparency = 1
			S.show("label", P + UP * 6, { tx = "TUTTO PIENO!", c = COLS[4], size = 1.2 })
			for _, t in ipairs(tiles) do
				G.after(t.r * 0.07, function()
					if t.p.Parent then
						S.anim(0.3, function(a)
							t.p.CFrame = CFrame.lookAt(t.q + UP * (3 * math.sin(a * math.pi)), t.q + UP * (3 * math.sin(a * math.pi)) + d)
						end)
					end
				end, "pixel salto")
			end
			S.hit(u, P, TILE * RINGS + 1, 8 * k, { knock = 10, up = 14, fx = item.fx, bag = bag })
		end, "pixel pieno")
		G.after(2.1, function()
			S.show("props", P + UP, { mode = "cube", c = c1, c2 = c2, n = 12, size = 0.5 })
			S.show("label", P + UP * 4, { tx = "PLIN!", c = c2, size = 0.9 })
			for _, t in ipairs(tiles) do
				S.fade(t.p, 0.2)
			end
			S.fly(bucket, bucket.Position, bucket.Position + UP * 12, 0.4, 0)
			S.fade(rim, 0.3)
			S.fade(handle, 0.3)
			S.remove(stream)
		end, "pixel fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			if ps.unit and ps.unit.alive then
				S.say(ps.unit.model, "8 BIT!", COLS[1], 0.6)
			end
			G.after(0.2, function()
				fill(ps, item)
			end, "pixel")
		end,
	}
end
