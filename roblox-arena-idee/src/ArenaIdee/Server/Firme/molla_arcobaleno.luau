-- MOLLA ARCOBALENO (stella L, throw): la molla che saltella da un nemico all'altro resta. In piu' accanto a te
-- si posa una MOLLA ARCOBALENO GIGANTE che si mette a camminare come sulle scale: si piega ad arco, gli anelli
-- passano uno dopo l'altro dall'altra parte e "TLON!"... tre capriole fino al nemico (ogni volta il cerchio
-- dice dove atterra). All'ultima gli piomba addosso, si schiaccia tutta e "BOING!": lo spara in aria come
-- un tappo e si allunga verso il cielo tutta contenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAINBOW = {
		Color3.fromRGB(240, 50, 60), Color3.fromRGB(255, 140, 40), Color3.fromRGB(255, 220, 50), Color3.fromRGB(80, 200, 90),
		Color3.fromRGB(60, 150, 255), Color3.fromRGB(120, 80, 220), Color3.fromRGB(220, 90, 220),
	}
	local N = 10
	local GAP = 0.32
	local FLIP = 0.55

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local c = G.fxColor(item.fx, item.colors[2] or RAINBOW[6])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local A0 = S.ground(G.pos(u))
				local dh = G.flatDir(A0, P)
				if dh.Magnitude < 0.1 then
					dh = dir
				end
				A0 = A0 + dh * 2.5
				local side = Vector3.new(-dh.Z, 0, dh.X)
				local step = math.max(2, (P - A0).Magnitude / 3)
				local feet = { A0, A0 + dh * step, A0 + dh * step * 2, P }
				local rings = {}
				for i = 1, N do
					rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.22, 2.6 * sz, 2.6 * sz), color = RAINBOW[((i - 1) % #RAINBOW) + 1], mat = "Neon", transp = 0.15, life = 3.4 })
				end
				local st = { leg = 1, a = 0, stretch = 1 }
				S.loop(function()
					if not rings[1].Parent then
						return false
					end
					local A, B = feet[st.leg], feet[st.leg + 1]
					local M = (A + B) / 2
					local half = (B - A).Magnitude / 2
					for i = 1, N do
						-- a ogni capriola la pila si rovescia: l'anello in cima parte per primo
						local j = (st.leg % 2 == 1) and i or (N + 1 - i)
						local delay = (N - j) / N * 0.5
						local f = math.clamp((st.a - delay) / 0.5, 0, 1)
						local phi = math.pi * S.ease.inOut(f)
						local rd = dh * (-math.cos(phi)) + UP * math.sin(phi)
						local h = ((j - 1) * GAP) * (1 - f) + ((N - j) * GAP) * f
						local pos = M + rd * half + UP * (h * st.stretch + 0.2)
						rings[i].CFrame = CFrame.fromMatrix(pos, rd, side)
					end
					return S.alive(rec)
				end, 3.4)
				S.say(A0 + UP * 5, "UNO, DUE...", RAINBOW[1], 0.6)
				local function flip(leg, last)
					st.leg = leg
					st.a = 0
					local B = feet[leg + 1]
					S.warn(B, 3.2 * sz, FLIP, c)
					S.anim(FLIP, function(a)
						st.a = a
					end, function()
						S.fx("thud", { pos = B, r = 2.5 })
						if not last then
							S.show("label", B + UP * 5, { tx = "TLON!", c = RAINBOW[leg + 2], size = 0.9 })
							if S.alive(rec) and u.alive then
								S.hit(u, B, 3.2 * sz, 4 * k, { knock = 8, fx = item.fx, bag = rec })
							end
						end
					end)
				end
				S.seq({
					{ 0, function()
						flip(1)
					end },
					{ FLIP, function()
						flip(2)
					end },
					{ FLIP * 2, function()
						flip(3, true)
					end },
					{ FLIP * 3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "BOING!", c = RAINBOW[3], size = 1.5 })
						S.show("rainbow", P, { r = 6 })
						S.fx("pulse", { c = c, pos = P + UP, r = 4 * sz })
						S.hit(u, P, 3.6 * sz, 10 * k, { knock = 6, up = 34, fx = item.fx, bag = rec })
						S.anim(0.15, function(a)
							st.stretch = 1 - 0.7 * a
						end, function()
							S.anim(0.5, function(a)
								st.stretch = 0.3 + 4.7 * S.ease.out(a)
							end)
						end)
					end },
					{ FLIP * 3 + 0.8, function()
						S.say(P + UP * 6, "WHEEE!", RAINBOW[5], 0.6)
						for i = 1, N do
							S.fade(rings[i], 0.4)
						end
					end },
				})
			end, "molla_arcobaleno")
		end,
	}
end
