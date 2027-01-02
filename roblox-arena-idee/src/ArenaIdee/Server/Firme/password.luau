-- PASSWORD (stella F, shield): oltre alla bolla protetta, davanti a te si accende un tastierino olografico
-- verde che digita da solo "PASSWORD: * * * *". Intanto a terra si disegna il ventaglio rosso del controllo
-- e una riga laser lo percorre da un lato all'altro ("VERIFICA..."). "ACCESSO NEGATO!": chi e' nel ventaglio
-- viene respinto e confuso, e sopra la sua testa resta un lucchetto che dopo un attimo si chiude: "CLIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 255, 120)
	local RED = Color3.fromRGB(255, 50, 60)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local gc = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, RED)
		local dir = S.dir(u, ps.aim)
		local RANGE, DEG = 20, 80
		local from = S.ground(G.pos(u))
		-- tastierino olografico davanti a te
		local pad = S.part({ size = Vector3.new(2.6, 3, 0.15), color = gc, neon = true, transp = 0.45, life = 2.2,
			cf = S.face(G.pos(u) + dir * 3 + UP * 1.5, dir) })
		local stars = { "PASSWORD: *", "PASSWORD: * *", "PASSWORD: * * *", "PASSWORD: * * * *" }
		for i = 1, 4 do
			G.after((i - 1) * 0.22, function()
				if pad.Parent then
					S.say(pad, stars[i], gc, 0.25)
					S.show("label", pad.Position + UP * 0.5, { tx = "BIP", c = gc, size = 0.4 })
				end
			end, "password")
		end
		-- il ventaglio rosso a terra e la riga laser che lo percorre (avviso fermo)
		S.fx("cone", { c = c, dir = dir, from = from + UP * 0.2, range = RANGE })
		S.warn(from + dir * (RANGE * 0.55), RANGE * 0.45, 0.95, c)
		local beam = S.part({ size = Vector3.new(0.25, 0.25, RANGE), color = c, neon = true, life = 1.2 })
		S.say(u.model, "VERIFICA...", c, 0.8)
		S.anim(0.9, function(a)
			if beam.Parent then
				local ang = math.rad(-DEG / 2 + DEG * a)
				local d = CFrame.Angles(0, ang, 0):VectorToWorldSpace(dir)
				local o = from + UP * 1.2
				beam.CFrame = CFrame.lookAt(o + d * (RANGE / 2), o + d * RANGE)
			end
		end, function()
			S.remove(beam)
		end)
		-- accesso negato
		G.after(0.95, function()
			S.remove(pad)
			if not (u.alive and u.root) then
				return
			end
			S.show("label", from + dir * 8 + UP * 6, { tx = "ACCESSO NEGATO!", c = c, size = 1.1 })
			S.show("glitch", u, { c = c, dur = 0.4 })
			local hit = {}
			local list = S.targets(u.team, from, RANGE)
			local cosA = math.cos(math.rad(DEG / 2))
			for i = 1, #list do
				local v = list[i].u
				local d = G.flatDir(from, G.pos(v))
				if d:Dot(dir) >= cosA then
					hit[#hit + 1] = v
					S.hitOne(u, v, 6 * k, { knock = 45, fx = item.fx, bag = bag })
					S.status(v, "confuse", 1.2, 1, u)
					S.fx("bolt", { c = c, from = G.pos(u) + UP * 2, to = G.pos(v) })
				end
			end
			-- lucchetti sopra la testa: si chiudono dopo 0,8 s
			for i = 1, math.min(#hit, 3) do
				local v = hit[i]
				local lock = S.prop("key", "padlock", { gc, Color3.fromRGB(30, 30, 30) }, 1.6)
				S.remove(lock, 1.4)
				S.anim(0.8, function(a)
					if lock.Parent and v.alive then
						S.place(lock, CFrame.new(G.pos(v) + UP * (4.5 + math.sin(a * 12) * 0.2)) * CFrame.Angles(0, a * 6, 0))
					end
				end, function()
					if not (lock.Parent and v.alive and u.alive) then
						return
					end
					S.show("label", G.pos(v) + UP * 6, { tx = "CLIC!", c = gc, size = 0.8 })
					S.hitOne(u, v, 3 * k, { knock = 5, slow = 1.2, fx = item.fx, bag = bag })
					S.fade(lock, 0.3)
				end)
			end
		end, "password")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
