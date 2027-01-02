-- PAVONE (stella E, potere): l'aura che confonde resta. In piu' un pavone ti si mette alle spalle e
-- apre la coda a ventaglio, piuma dopo piuma; gli occhi delle piume si accendono uno a uno ("TIN...
-- TIN...") e a meta' compare il cerchio blu (l'avviso). Quando sono tutti accesi la coda lampeggia
-- "OOOH!": chi e' nel cerchio prende un colpo di luce e chi stava guardando verso di te resta incantato
-- con le spirali negli occhi. Poi il pavone richiude la coda e se ne va impettito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(30, 90, 220)
	local TEAL = Color3.fromRGB(20, 170, 140)
	local GOLD = Color3.fromRGB(255, 210, 70)

	local function fan(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = item.colors or {}
		local c1 = G.fxColor(item.fx, cols[1] or BLUE)
		local c2 = cols[2] or TEAL
		local ce = cols[3] or GOLD
		local r = ((item.p and item.p.radius) or 13) * math.max(1, math.sqrt(item.size or 1))
		local bird = S.model(item, { height = 3 })
		S.remove(bird, 3.6)
		local N = 7
		local feathers, eyes = {}, {}
		for i = 1, N do
			feathers[i] = S.part({ size = Vector3.new(0.9, 5, 0.15), color = (i % 2 == 0) and c2 or c1, life = 3.6 })
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(20, 30, 60), life = 3.6 })
		end
		local open, lit = 0, 0
		S.loop(function(dt, t)
			if not (u.alive and u.root and bird.Parent) then
				S.remove(bird)
				return false
			end
			local dir = S.dir(u)
			local base = S.ground(G.pos(u) - dir * 3)
			local cf = S.face(base, dir)
			S.place(bird, cf)
			local hub = cf * CFrame.new(0, 2, 0.8)
			for i = 1, N do
				local ang = (i - (N + 1) / 2) / ((N - 1) / 2) * 1.3 * open
				local f = hub * CFrame.Angles(0, 0, ang) * CFrame.Angles(-0.25 * open, 0, 0)
				if feathers[i].Parent then
					feathers[i].CFrame = f * CFrame.new(0, 2.5 * open + 0.3, 0)
					feathers[i].Size = Vector3.new(0.9, 0.6 + 4.4 * open, 0.15)
					eyes[i].CFrame = f * CFrame.new(0, 4.5 * open + 0.3, 0.12)
				end
			end
			return true
		end, 3.6)
		S.say(bird, "KRAAA!", c1, 0.8)
		S.anim(0.6, function(a)
			open = S.ease.back(a)
		end)
		-- gli occhi si accendono uno a uno
		for i = 1, N do
			G.after(0.5 + i * 0.18, function()
				if eyes[i].Parent then
					lit = lit + 1
					eyes[i].Color = ce
					eyes[i].Material = Enum.Material.Neon
					if i == 3 then
						S.warn(S.ground(G.pos(u)), r, 0.9, c1)
					end
				end
			end, "occhio piuma")
		end
		G.after(1.9, function()
			if not (u.alive and bird.Parent) then
				return
			end
			local me = G.pos(u)
			S.say(bird, "OOOH!", ce, 1)
			S.flash(me + UP * 3, ce, r)
			S.show("sparkle", u, { c = ce, n = 16 })
			local n, list = S.hit(u, S.ground(me), r, 6 * k, { knock = 15, fx = item.fx, bag = bag })
			for i = 1, #list do
				local o = list[i].u
				local look = o.root and o.root.CFrame.LookVector or Vector3.new(0, 0, -1)
				local toMe = G.flatDir(G.pos(o), me)
				local fl = Vector3.new(look.X, 0, look.Z)
				if fl.Magnitude > 0.01 and fl.Unit:Dot(toMe) > 0.2 then
					S.status(o, "charm", 1.5, 1, u)
					S.show("glyphs", o, { tx = "@", c = c1, n = 6, mode = "spin", dur = 1.5 })
					S.say(o.model, "CHE BELLO...", ce, 1.2)
				else
					S.status(o, "confuse", 1, 1, u)
				end
			end
			-- la coda si richiude
			G.after(0.8, function()
				S.anim(0.5, function(a)
					open = 1 - a
				end, function()
					if bird.Parent then
						S.fade(bird, 0.4)
					end
				end)
			end, "coda chiusa")
		end, "ventaglio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			fan(ps, item)
		end,
	}
end
