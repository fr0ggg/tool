-- PORTA (stella S, force): la porta che respinge tutti resta. Al primo colpo e poi ogni terzo, alle spalle
-- del nemico sale da terra una PORTA DI CASA che si apre su... un TRASLOCO! "TOC TOC, PERMESSO!": dall'altra
-- parte qualcuno spinge un DIVANO enorme che non passa: sbatte sugli stipiti e da' una spallata al nemico,
-- "NON PASSA!". "DI TRAVERSO!": il divano si mette in piedi e "POP!" schizza fuori come un tappo (il cerchio
-- e' l'avviso), travolgendo il nemico. Atterra piu' in la' sui suoi piedini: "AH... CHE COMODO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 95, 55)
	local FRAME = Color3.fromRGB(240, 235, 220)
	local SOFA = Color3.fromRGB(70, 140, 120)
	local GOLD = Color3.fromRGB(235, 190, 70)

	local function trasloco(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		w.portaT = G.now() + 3.8
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or WOOD
		local cS = item.colors[2] or SOFA
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local D = P + d * 5
		local F = CFrame.lookAt(D, D - d)
		local L = 3.7
		local jl = S.part({ size = Vector3.new(0.5, 7.4, 0.6), color = FRAME, life = L })
		local jr = S.part({ size = Vector3.new(0.5, 7.4, 0.6), color = FRAME, life = L })
		local top = S.part({ size = Vector3.new(5.4, 0.5, 0.6), color = FRAME, life = L })
		local panel = S.part({ size = Vector3.new(4.4, 7, 0.3), color = cD, mat = "Wood", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = c, mat = "Metal", life = L })
		local seat = S.part({ size = Vector3.new(7, 1.2, 2.6), color = cS, mat = "Fabric", life = L })
		local back = S.part({ size = Vector3.new(7, 2, 0.7), color = cS, mat = "Fabric", life = L })
		local al = S.part({ size = Vector3.new(0.8, 1.7, 2.6), color = cS, mat = "Fabric", life = L })
		local ar = S.part({ size = Vector3.new(0.8, 1.7, 2.6), color = cS, mat = "Fabric", life = L })
		-- rise: porta fuori da terra; door: apertura dell'anta; sz/roll/wx: divano nel telaio; fly: divano in volo
		local st = { rise = 0, door = 0, sz = 4, roll = 0, wx = 0, fly = nil }
		for _, p in ipairs({ seat, back, al, ar }) do
			p.Transparency = 1
		end
		S.loop(function(dt, t)
			if not panel.Parent then
				return false
			end
			local f = CFrame.new(UP * (-8 * (1 - st.rise))) * F
			jl.CFrame = f * CFrame.new(-2.45, 3.7, 0)
			jr.CFrame = f * CFrame.new(2.45, 3.7, 0)
			top.CFrame = f * CFrame.new(0, 7.4, 0)
			panel.CFrame = f * CFrame.new(-2.2, 3.5, 0) * CFrame.Angles(0, -1.75 * st.door, 0) * CFrame.new(2.2, 0, 0)
			knob.CFrame = panel.CFrame * CFrame.new(1.6, 0, -0.3)
			local sc = st.fly or (f * CFrame.new(st.wx, 1.3 + 2.3 * math.sin(st.roll), st.sz) * CFrame.Angles(0, 0, st.roll))
			seat.CFrame = sc
			back.CFrame = sc * CFrame.new(0, 1.4, 1)
			al.CFrame = sc * CFrame.new(-3.5, 0.6, 0)
			ar.CFrame = sc * CFrame.new(3.5, 0.6, 0)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.out(a)
		end)
		S.seq({
			{ 0.35, function()
				S.say(top, "TOC TOC, PERMESSO!", FRAME, 0.7)
				S.anim(0.3, function(a)
					st.door = S.ease.out(a)
				end)
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 0.6, function()
				for _, p in ipairs({ seat, back, al, ar }) do
					p.Transparency = 0
				end
				S.anim(0.4, function(a)
					st.sz = 4 - 3.6 * S.ease.out(a)
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.say(seat, "NON PASSA!", cS, 0.6)
				S.show("label", P + UP * 5, { tx = "TUNK!", c = cS, size = 0.8 })
				S.anim(0.25, function(a)
					st.sz = 0.4 - 1.4 * math.sin(a * math.pi)
					st.wx = math.sin(a * 30) * 0.3
				end)
				S.hit(u, P + d * 1.5, 3.5, 3 * k, { knock = 8, fx = item.fx, bag = bag })
			end },
			{ 1.3, function()
				S.say(top, "DI TRAVERSO!", FRAME, 0.6)
				S.warn(P, 4, 0.75, c)
				S.anim(0.4, function(a)
					st.roll = math.pi / 2 * S.ease.inOut(a)
					st.wx = 0
				end)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", D + UP * 6, { tx = "POP!", c = c, size = 1.3 })
				S.fx("poof", { c = FRAME, pos = D + UP * 3, r = 3 })
				local seen = {}
				local from = (F * CFrame.new(0, 3.6, 0.4)).Position
				local to = S.ground(P - d * 7) + UP * 1.3
				local last = from
				S.anim(0.45, function(a)
					local p = from:Lerp(to, a) + UP * (3 * 4 * a * (1 - a))
					st.fly = CFrame.lookAt(p, p + d) * CFrame.Angles(0, 0, (1 - a) * math.pi / 2)
					S.sweep(u, last, p, 3, 9 * k, { knock = 24, up = 6, fx = item.fx, bag = bag }, seen)
					last = p
				end, function()
					S.fx("thud", { pos = to, r = 3 })
					S.say(seat, "AH... CHE COMODO", cS, 0.8)
				end)
			end },
			{ 2.7, function()
				S.anim(0.3, function(a)
					st.door = 1 - a
				end)
			end },
			{ 3.1, function()
				S.anim(0.35, function(a)
					st.rise = 1 - a
				end)
				for _, p in ipairs({ seat, back, al, ar }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.portaT or 0) then
				return
			end
			trasloco(ps, item, w)
		end,
	}
end
