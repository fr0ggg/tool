-- LIANA (stella F, move): ti aggrappi e voli via come sempre, ma la liana che lasci resta appesa a un ramo
-- con un grappolo di noci di cocco legato in fondo. Il grappolo si tira indietro scricchiolando
-- ("CRIIC...") mentre a terra si accende la scia verde del suo arco, poi parte come un pendolo e spazza
-- avanti e indietro chi ti stava inseguendo. Alla fine la liana si spezza ("CRAC!") e i cocchi cadono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VINE = Color3.fromRGB(60, 120, 40)
	local NUT = Color3.fromRGB(110, 70, 35)
	local WOOD = Color3.fromRGB(95, 65, 40)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or VINE)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local start = S.ground(G.pos(u))
		local dir = S.dir(u, ps.aim)
		local L = 11 * sz
		local AMP = math.rad(75)
		-- il ramo sta sopra il punto a meta' strada: il cocco spazza tutto l'arco
		local M = S.ground(start + dir * (L * 0.65))
		local pivot = M + UP * (L + 3)
		local branch = S.part({ size = Vector3.new(1, 1, 9), color = WOOD, mat = "Wood", life = 5,
			cf = CFrame.lookAt(pivot, pivot + Vector3.new(-dir.Z, 0, dir.X)) })
		local vine = S.part({ size = Vector3.new(0.3, 0.3, 1), color = item.colors[1] or VINE, mat = "Grass", life = 5 })
		local nuts = {}
		for i = 1, 3 do
			nuts[i] = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5) * sz, color = NUT, mat = "Wood", life = 5 })
		end
		local st = { ang = 0, seen = {} }
		local function bob()
			return pivot + dir * (math.sin(st.ang) * L) - UP * (math.cos(st.ang) * L)
		end
		local function put()
			if not vine.Parent then
				return
			end
			local b = bob()
			vine.Size = Vector3.new(0.3, 0.3, (b - pivot).Magnitude)
			vine.CFrame = CFrame.lookAt((pivot + b) / 2, b)
			for i = 1, 3 do
				local a = i * 2.1
				nuts[i].CFrame = CFrame.new(b + Vector3.new(math.cos(a), 0, math.sin(a)) * 0.7 * sz + UP * ((i == 3) and -0.6 or 0) * sz)
			end
		end
		-- si tira indietro verso di te: avviso a terra su tutto l'arco
		local span = math.sin(AMP) * L
		local strip = S.part({ size = Vector3.new(3 * sz, 0.1, span * 2 + 3), color = c, neon = true, transp = 0.5, life = 1,
			cf = S.face(M + UP * 0.08, dir) })
		S.say(branch, "CRIIC...", c, 0.8)
		S.anim(0.8, function(a)
			st.ang = -AMP * S.ease.out(a)
			put()
		end)
		-- il pendolo: tre passate, ogni passata colpisce una volta
		G.after(0.9, function()
			S.remove(strip)
			if not vine.Parent then
				return
			end
			S.show("label", M + UP * 7, { tx = "SWOOOSH!", c = c, size = 1 })
			local last = bob()
			local pass = 0
			S.loop(function(dt, t)
				if not (vine.Parent and u.alive) or t > 2.1 then
					return false
				end
				-- oscillazione che si smorza: periodo 1,4 s
				local damp = 1 - t * 0.2
				st.ang = -AMP * damp * math.cos(t * math.pi / 0.7)
				local p = math.floor(t / 0.7)
				if p ~= pass then
					pass = p
					st.seen = {}
				end
				put()
				local b = bob()
				S.sweep(u, last, b, 2 * sz, 5 * k, { knock = 40, up = 12, fx = item.fx, bag = bag }, st.seen)
				last = b
				return true
			end, 2.2)
		end, "liana")
		-- la liana si spezza, i cocchi cadono
		G.after(3.1, function()
			if not vine.Parent then
				return
			end
			local b = bob()
			S.say(b, "CRAC!", WOOD, 0.8)
			S.remove(vine)
			S.fade(branch, 0.6)
			for i = 1, 3 do
				local n = nuts[i]
				S.fly(n, n.Position, S.ground(b + Vector3.new(math.random() * 6 - 3, 0, math.random() * 6 - 3)) + UP * 0.7, 0.5, 2, function()
					S.show("label", n.Position + UP * 2, { tx = "TOC!", c = NUT, size = 0.5 })
					S.fade(n, 0.6)
				end)
			end
		end, "liana")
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
