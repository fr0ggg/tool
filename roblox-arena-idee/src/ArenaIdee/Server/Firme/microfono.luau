-- MICROFONO (stella D, potere): l'urlo normale resta. Poi davanti a te compare l'asta col microfono:
-- "PROVA... PROVA..." e due colpetti (tic, tic, piccoli anelli). Si accende il cerchio rosso e parte il fischio
-- di ritorno "FIIIIII!": tutti quelli vicini restano storditi. Poi la nota altissima "LAAAAAA!": tre anelli
-- di suono si allargano uno dopo l'altro e spingono via i nemici. Il microfono si inchina e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 70, 70)
	local NOTE = Color3.fromRGB(120, 220, 255)
	local SILVER = Color3.fromRGB(200, 200, 210)

	local function concert(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, NOTE)
		local dir = S.dir(u, ps.aim)
		local spot = S.ground(G.pos(u) + dir * 2.5)
		local mic = S.prop("instrument", "microphone", { item.colors[1] or Color3.fromRGB(30, 30, 30), item.colors[2] or SILVER }, 3.5)
		local face = S.face(spot, -dir)
		S.place(mic, face)
		local function tilt(ang, time)
			S.anim(time, function(a)
				if mic.Parent then
					S.place(mic, face * CFrame.Angles(ang * math.sin(a * math.pi), 0, 0))
				end
			end)
		end
		S.say(mic, "PROVA... PROVA...", Color3.new(1, 1, 1), 1)
		local center = G.pos(u)
		S.seq({
			{ 0.3, function()
				tilt(0.2, 0.2)
				S.show("ring", spot + UP * 3, { c = SILVER, r = 3, n = 1 })
			end },
			{ 0.65, function()
				tilt(0.2, 0.2)
				S.show("ring", spot + UP * 3, { c = SILVER, r = 3, n = 1 })
			end },
			-- fischio di ritorno: avviso, poi tutti storditi
			{ 0.9, function()
				if not u.alive then
					return
				end
				center = S.ground(G.pos(u))
				S.warn(center, 15, 0.7, RED)
				S.show("glyphs", spot + UP * 4, { tx = "!", c = RED, n = 4 })
			end },
			{ 1.6, function()
				if not (u.alive and mic.Parent) then
					return
				end
				S.show("label", spot + UP * 5, { tx = "FIIIIII!", c = RED })
				S.show("flash", center, { c = Color3.new(1, 1, 1), r = 16 })
				S.shake(center, 1)
				S.hit(u, center, 15, 3 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = bag })
			end },
			-- la nota: avviso grande, poi tre anelli che spingono via
			{ 2.0, function()
				if not u.alive then
					return
				end
				center = S.ground(G.pos(u))
				S.warn(center, 17, 0.7, c)
				S.show("bubble", mic, { tx = "LAAAAAA!", c = c, dur = 1.6 })
			end },
		})
		for i = 1, 3 do
			S.seq({ { 2.7 + (i - 1) * 0.35, function()
				if not (u.alive and mic.Parent) then
					return
				end
				S.show("glyphs", spot + UP * 4, { tx = "~", c = c, n = 3, mode = "rise" })
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4, 4), color = c, neon = true, transp = 0.5, life = 0.8,
					cf = CFrame.new(center + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2) })
				local seen = {}
				S.anim(0.5, function(a)
					local r = 2 + 15 * a
					if ring.Parent then
						ring.Size = Vector3.new(0.3, r * 2, r * 2)
						ring.Transparency = 0.5 + 0.5 * a
					end
					if u.alive then
						local _, list = S.hit(u, center, r, 4 * k, { knock = 55, fx = item.fx, bag = bag, skip = seen })
						for j = 1, #(list or {}) do
							seen[list[j].u] = true
						end
					end
				end, function()
					S.remove(ring)
				end)
			end } })
		end
		S.seq({ { 3.9, function()
			if mic.Parent then
				tilt(0.6, 0.5)
				S.say(mic, "GRAZIE!", c, 0.8)
				S.seq({ { 0.5, function()
					if mic.Parent then
						S.fade(mic, 0.4)
					end
				end } })
			end
		end } })
		S.remove(mic, 5.5)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			concert(ps, item)
		end,
	}
end
