-- BARRA DI CARICAMENTO (stella M, raggio): la barra infinita che brucia resta. Al primo raggio e poi ogni
-- tre sopra la tua testa compare una BARRA DI CARICAMENTO gigante che si riempie in un lampo... e si
-- blocca al 99%: "99%..." "99%..." (trema, e intanto sul nemico c'e' gia' il mirino rosso). Tu sbuffi
-- "DAI!", lei fa "100%!", si gira verso il nemico e gli spara addosso tutto il riempimento verde come un ariete.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 255, 120)
	local BLACK = Color3.fromRGB(20, 20, 25)
	local RED = Color3.fromRGB(255, 60, 60)
	local W = 10

	local function charge(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 55)
		if not e then
			return false
		end
		w.barraT = G.now() + 3
		local k = S.mul(item)
		local cG = item.colors[1] or GREEN
		local cK = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cG)
		local L = 2.7
		local frame = S.part({ size = Vector3.new(W + 0.6, 1.8, 0.4), color = cK, life = L })
		local fill = S.part({ size = Vector3.new(0.1, 1.2, 0.5), color = cG, neon = true, life = L })
		local st = { f = 0, shake = 0, yaw = 0, P = nil }
		S.loop(function(dt, t)
			if not (frame.Parent and u.alive and u.root) then
				return false
			end
			local O = G.pos(u) + UP * 7
			local look = u.root.CFrame.LookVector
			if st.P then
				look = G.flatDir(O, st.P)
			end
			local cf = CFrame.lookAt(O, O + look) * CFrame.Angles(0, st.yaw, 0)
			cf = cf * CFrame.new(math.sin(t * 40) * 0.15 * st.shake, 0, 0)
			frame.CFrame = cf
			local len = math.max(0.1, W * st.f)
			fill.Size = Vector3.new(len, 1.2, 0.5)
			fill.CFrame = cf * CFrame.new(-W / 2 + len / 2, 0, 0)
			return true
		end, L)
		S.anim(0.55, function(a)
			st.f = 0.99 * S.ease.out(a)
		end, function()
			S.say(frame, "99%", cG, 0.4)
		end)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				local t = S.enemy(u, 55)
				st.P = S.ground(t and G.pos(t) or S.front(u, 20))
				st.shake = 1
				S.warn(st.P, 3.5, 1.2, RED)
				local A = S.ground(G.pos(u))
				S.part({ size = Vector3.new(0.5, 0.1, (st.P - A).Magnitude), color = RED, neon = true, transp = 0.5, cf = CFrame.lookAt(A:Lerp(st.P, 0.5) + UP * 0.1, st.P + UP * 0.1), life = 1.2 })
				S.say(frame, "99%...", cG, 0.4)
			end },
			{ 1.05, function()
				S.say(frame, "99%......", cG, 0.4)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.say(u.model, "DAI!", Color3.fromRGB(255, 255, 255), 0.4)
				st.shake = 0
				st.f = 1
				S.show("label", G.pos(u) + UP * 10, { tx = "100%!", c = cG, size = 1.1 })
				S.anim(0.2, function(a)
					st.yaw = (math.pi / 2) * a
				end)
			end },
			{ 1.8, function()
				if not (u.alive and st.P) then
					return
				end
				local O = G.pos(u) + UP * 7
				local T = st.P + UP * 1.5
				local ram = S.part({ size = Vector3.new(1.2, 1.2, 0.2), color = cG, neon = true, life = 0.8 })
				S.anim(0.12, function(a)
					if ram.Parent then
						local tip = O:Lerp(T, a)
						ram.Size = Vector3.new(1.2, 1.2, math.max(0.2, (tip - O).Magnitude))
						ram.CFrame = CFrame.lookAt((O + tip) / 2, tip)
					end
				end, function()
					S.fade(ram, 0.4)
				end)
				st.f = 0
				S.show("label", st.P + UP * 5, { tx = "CARICATO!", c = c, size = 1.3 })
				S.show("props", st.P + UP, { c = cG, n = 8, mode = "cube" })
				S.fx("beamhit", { c = c, pos = st.P })
				S.line(u, O, T, 2.2, 15 * k, { knock = 28, up = 8, fx = item.fx, bag = w })
			end },
			{ 2.2, function()
				S.fade(frame, 0.4)
				S.fade(fill, 0.4)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w then
				return
			end
			-- il primo colpo con un nemico a tiro, poi uno ogni 3
			w.barraN = (w.barraN or 2) + 1
			if w.barraN < 3 or G.now() < (w.barraT or 0) then
				return
			end
			if charge(ps, item, w) then
				w.barraN = 0
			end
		end,
	}
end
