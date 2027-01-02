-- FUCILE A POMPA (stella C, arma): i colpi normali restano. Al primo colpo e poi ogni 3, la "SPALLATA":
-- la pompa scorre avanti e indietro due volte ("CLACK-CLACK!") mentre a terra si accende la corsia
-- (0,6 s, l'avviso). Poi il colpo diventa un MURO di vento e pallini che avanza: chi incontra resta
-- schiacciato contro il muro e viene spinto per molti metri, poi sbalzato via. Il rinculo ti fa
-- scivolare indietro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 90, 50)
	local BLAST = Color3.fromRGB(255, 200, 120)

	local function muzzleOf(u)
		local m = G.muzzle and G.muzzle(u)
		local chest = u.root.Position + UP * 1.5
		if typeof(m) ~= "Vector3" or (m - chest).Magnitude > 8 then
			return chest + u.root.CFrame.LookVector * 1.5
		end
		return m
	end

	local function shove(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BLAST)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local width = 4.5 * math.max(1, math.sqrt(item.size or 1))
		-- la pompa che scorre due volte
		local pump = S.part({ size = Vector3.new(0.5, 0.5, 1), color = WOOD, life = 0.8 })
		S.anim(0.6, function(a)
			if u.alive and u.root then
				local m = muzzleOf(u)
				local back = math.abs(math.sin(a * math.pi * 2)) * 0.8
				pump.CFrame = CFrame.lookAt(m - dir * (0.8 + back) - UP * 0.2, m + dir)
			end
		end, function()
			S.remove(pump)
		end)
		S.say(u.model, "CLACK-CLACK!", WOOD, 0.7)
		for i = 1, 4 do
			S.warn(S.ground(G.pos(u) + dir * (i * 4.5)), width, 0.6, c)
		end
		S.seq({
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				local m = muzzleOf(u)
				S.fx("muzzle", { pos = m, c = c })
				S.fx("cone", { from = m, dir = dir, range = 10, c = c })
				S.show("label", m + UP * 2, { tx = "BRAAM!", c = c })
				-- rinculo
				G.motion(u, "dash", -dir * 45, 0.25)
				local base = G.pos(u) + dir * 2
				local wall = S.part({ size = Vector3.new(width * 2, 5, 0.6), color = c, neon = true, transp = 0.55, life = 1 })
				local caught = {}
				local list = {}
				S.anim(0.5, function(a)
					local p = base + dir * (20 * S.ease.out(a))
					wall.CFrame = S.face(S.ground(p) + UP * 2.5, dir)
					wall.Transparency = 0.55 + 0.4 * a
					for _, e in ipairs(G.targets(u.team, p, width + 1)) do
						local o = e.u
						local off = G.pos(o) - p
						if math.abs(off:Dot(side)) <= width and not caught[o] then
							caught[o] = true
							list[#list + 1] = o
							S.hitOne(u, o, 8 * k, { knock = 0, fx = item.fx, bag = w })
							S.fx("hit", { pos = G.pos(o), c = c })
						end
					end
					-- chi e' preso resta incollato al muro
					for i = 1, #list do
						local o = list[i]
						if o.alive then
							local ahead = (G.pos(o) - p):Dot(dir)
							if ahead < 1.5 then
								G.pull(o, dir * (1.5 - ahead))
							end
						end
					end
				end, function()
					S.remove(wall)
					for i = 1, #list do
						local o = list[i]
						if o.alive then
							G.knock(o, dir * 70 + UP * 22)
							S.hitOne(u, o, 4 * k, { knock = 0, bag = w })
							S.say(G.pos(o) + UP * 3, "UOOOH!", c, 0.7)
						end
					end
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return shove(ps, item, w)
		end,
	}
end
