-- PUGNO (stella B, arma): i pugni normali restano. Ogni quarto pugno carichi facendo il mulinello col
-- braccio: tre scie di vento ti girano sulla spalla sempre piu' veloci ("GIRA... GIRA...") mentre davanti
-- a te si accende la corsia. Poi il guantone parte e si ingrandisce cinque volte: "SBAM!", chi sta davanti
-- vola via lontanissimo. Il guantone torna piccolo e sparisce in uno sbuffo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WIND = Color3.fromRGB(235, 245, 255)
	local RED = Color3.fromRGB(220, 40, 40)

	local function haymaker(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local dir = S.dir(u, ps.aim)
		local reach = 10 * sz
		item.ready = math.max(item.ready or 0, G.now() + 2)

		-- 1) il mulinello: tre scie che girano sulla spalla
		S.say(u.model, "GIRA... GIRA...", WIND, 0.8)
		local trails = {}
		for i = 1, 3 do
			trails[i] = S.part({ size = Vector3.new(0.25, 0.25, 2.2), color = WIND, neon = true, transp = 0.35, life = 1.2 })
		end
		local spin = 0
		S.anim(0.8, function(a, dt)
			if not (u.alive and u.root) then
				return
			end
			spin = spin + dt * (8 + a * 22)
			local d = S.dir(u, ps.aim)
			local sd = Vector3.new(-d.Z, 0, d.X)
			local shoulder = u.root.Position + UP * 1.2 + sd * 1.4
			for i = 1, 3 do
				local t = trails[i]
				if t.Parent then
					local ang = spin + i * (math.pi * 2 / 3)
					local p = shoulder + (UP * math.cos(ang) + d * math.sin(ang)) * 1.8
					local tang = (UP * -math.sin(ang) + d * math.cos(ang))
					t.CFrame = CFrame.lookAt(p, p + tang)
				end
			end
		end, function()
			for i = 1, 3 do
				S.remove(trails[i])
			end
		end)
		S.show("smoke", u.model, { c = WIND, n = 4 })
		local g0 = S.ground(G.pos(u))
		S.fx("line", { from = g0 + dir + UP * 0.15, to = g0 + dir * reach + UP * 0.15, c = c, w = 2.5 })
		S.warn(g0 + dir * (reach * 0.55), 3.5 * sz, 0.8, c)

		S.seq({
			-- 2) il guantone gigante
			{ 0.8, function()
				if not (u.alive and u.root) then
					return
				end
				dir = S.dir(u, ps.aim)
				local from = u.root.Position + UP * 0.6 + dir * 1.5
				local glove = S.prop("glove", "boxing", { c, Color3.fromRGB(255, 255, 255) }, 1.3)
				S.place(glove, S.face(from, dir))
				S.grow(glove, 1, 5 * sz, 0.15)
				S.anim(0.15, function(a)
					if glove.Parent then
						S.place(glove, S.face(from + dir * (reach * 0.55 * S.ease.out(a)), dir))
					end
				end)
				S.seq({
					{ 0.12, function()
						if not u.alive then
							return
						end
						local hitPos = from + dir * reach * 0.55
						S.line(u, from, from + dir * reach, 3 * sz, 14 * k, { bag = w, fx = item.fx, knock = 170, up = 45 })
						S.show("label", hitPos, { tx = "SBAM!", c = c })
						S.show("shake", hitPos, { r = 25, size = 1.5 })
						S.fx("blast", { pos = hitPos, r = 4 * sz, c = WIND })
					end },
					-- 3) torna piccolo e sparisce
					{ 0.5, function()
						if glove.Parent then
							S.grow(glove, 5 * sz, 0.5, 0.25)
							S.fx("poof", { pos = S.cf(glove).Position, r = 2, c = WIND })
							G.after(0.3, function()
								S.remove(glove)
							end, "guantone")
						end
					end },
				})
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 4 ~= 3 then
				return false
			end
			return haymaker(ps, item, w)
		end,
	}
end
