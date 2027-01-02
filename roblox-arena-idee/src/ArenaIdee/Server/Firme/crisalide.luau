-- CRISALIDE (stella F, trasformazione): ti trasformi come sempre in super farfalla, ma con l'uscita in
-- scena: un bozzolo verde e oro ti avvolge appeso a un filo e trema ("CRIC... CRAC...", grande cerchio
-- d'avviso), poi si spacca in schegge dorate che colpiscono chi e' vicino: "SBOCCIATA!". Sulla schiena
-- ti restano due enormi ali colorate che sbattono: due battiti d'ala sparano raffiche di polvere d'oro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)

	local function bloom(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local cG = item.colors[1] or Color3.fromRGB(80, 190, 90)
		local cO = G.fxColor(item.fx, item.colors[2] or GOLD)
		local R = 15
		local center = S.ground(G.pos(u))
		local pod = S.part({ shape = "Ball", size = Vector3.new(4.5, 7.5, 4.5), color = cG, mat = "Fabric", transp = 0.15, life = 1.2 })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 4.7, 4.7), color = cO, neon = true, life = 1.2 })
		local thread = S.part({ size = Vector3.new(0.12, 8, 0.12), color = Color3.fromRGB(240, 240, 230), life = 1.2 })
		S.loop(function(dt, t)
			if not (pod.Parent and u.alive and u.root) then
				return false
			end
			local p = u.root.Position + UP * 0.5
			local wob = CFrame.Angles(math.sin(t * 30) * 0.08 * t, 0, math.cos(t * 26) * 0.08 * t)
			pod.CFrame = CFrame.new(p) * wob
			band.CFrame = CFrame.new(p) * wob * CFrame.Angles(0, 0, math.pi / 2)
			thread.CFrame = CFrame.new(p + UP * 7.5)
			return true
		end, 1.2)
		S.say(pod, "CRIC... CRAC...", cO, 1)
		S.warn(center, R, 1, cO)
		local wings = {}
		S.seq({
			{ 1.0, function()
				if not (u.alive and u.root) then
					return
				end
				S.remove(pod)
				S.remove(band)
				S.remove(thread)
				S.show("label", u, { tx = "SBOCCIATA!", c = cO, size = 1.3 })
				S.show("props", G.pos(u), { mode = "wedge", c = cG, n = 10, size = 0.7 })
				S.fx("nova", { pos = G.pos(u), r = R, c = cO })
				S.hit(u, G.pos(u), R, 7 * k, { knock = 32, up = 8, fx = item.fx, bag = bag })
				-- le ali sulla schiena che sbattono
				for i = 1, 2 do
					wings[i] = S.part({ shape = "Wedge", size = Vector3.new(0.2, 5, 4), color = (i == 1) and cO or cG, neon = true, transp = 0.2, life = 4 })
				end
				S.loop(function(dt, t)
					if not (u.alive and u.root and wings[1].Parent) then
						return false
					end
					local back = u.root.CFrame * CFrame.new(0, 1.2, 0.8)
					local flap = 0.5 + math.sin(t * 9) * 0.45
					wings[1].CFrame = back * CFrame.Angles(0, flap, 0) * CFrame.new(-0.1, 0, 2)
					wings[2].CFrame = back * CFrame.Angles(0, -flap, 0) * CFrame.new(0.1, 0, 2)
					return true
				end, 4)
			end },
		})
		-- due battiti d'ala: raffiche di polvere d'oro verso il nemico
		for n = 1, 2 do
			G.after(1.3 + (n - 1) * 1.1, function()
				if not (u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 30)
				if not e then
					return
				end
				local lock = S.ground(G.pos(e))
				S.warn(lock, 3.5, 0.6, cO)
				S.say(u.model, "FLAP!", cG, 0.6)
				G.after(0.6, function()
					if not (u.alive and u.root) then
						return
					end
					local from = G.pos(u)
					local d = G.flatDir(from, lock)
					S.fx("cone", { c = cO, dir = d, from = from, range = 22 })
					S.show("sparkle", lock + UP * 2, { c = cO, n = 12 })
					S.cone(u, from, d, 22, 40, 4 * k, { knock = 30, fx = item.fx, bag = bag })
				end, "crisalide raffica")
			end, "crisalide ali")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			bloom(ps, item)
		end,
	}
end
