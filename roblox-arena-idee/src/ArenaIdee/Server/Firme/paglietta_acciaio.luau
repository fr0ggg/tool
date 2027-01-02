-- PAGLIETTA D'ACCIAIO (stella S, throw): la pallina di lana d'acciaio che rimbalza tra i nemici resta. In
-- piu' sotto il nemico compare una TEGLIA da forno tutta INCROSTATA, e una paglietta gigante tutta ricci ci
-- salta sopra: "SFREGA! SFREGA!", strofina avanti e indietro a tutta forza (il cerchio e' l'avviso) e le
-- croste volano via. La teglia ora brilla come uno specchio: "GUARDA CHE LUCIDO!", si alza in piedi e
-- "PLING!" gli manda un riflesso abbagliante che lo stordisce. La paglietta torna da te a rimbalzi: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local TRAY = Color3.fromRGB(90, 95, 105)
	local CRUST = Color3.fromRGB(110, 70, 35)
	local SHINE = Color3.fromRGB(235, 245, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			-- niente scintille: la scossa della voce base non si ripete qui (resta solo se cambi l'effetto)
			local fx = (item.fx ~= "shock") and item.fx or nil
			local cS = item.colors[1] or STEEL
			local c = fx and G.fxColor(fx, SHINE) or SHINE
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local rot = CFrame.lookAt(Vector3.new(), sd)
				local L = 3.9
				local tray = S.part({ size = Vector3.new(5, 0.3, 8), color = TRAY, mat = "Metal", life = L })
				local rims = {}
				local roff = { CFrame.new(2.5, 0.35, 0), CFrame.new(-2.5, 0.35, 0), CFrame.new(0, 0.35, 4), CFrame.new(0, 0.35, -4) }
				local rsz = { Vector3.new(0.3, 0.7, 8), Vector3.new(0.3, 0.7, 8), Vector3.new(5, 0.7, 0.3), Vector3.new(5, 0.7, 0.3) }
				for i = 1, 4 do
					rims[i] = S.part({ size = rsz[i], color = TRAY, mat = "Metal", life = L })
				end
				local crust = {}
				for i = 1, 4 do
					crust[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.6, 1.6), color = CRUST, life = L })
				end
				local pad = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.6), color = cS, mat = "Metal", life = L })
				local curl = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cS, mat = "Metal", life = L })
				-- tilt: teglia che si alza a specchio; pp: posizione della paglietta
				local st = { tilt = 0, pp = G.pos(u) + UP * 2 }
				S.loop(function(dt, t)
					if not tray.Parent then
						return false
					end
					local f = CFrame.new(P + UP * 0.2) * rot * CFrame.new(0, 0, -4) * CFrame.Angles(-st.tilt * 1.3, 0, 0) * CFrame.new(0, 0, 4)
					tray.CFrame = f
					for i = 1, 4 do
						rims[i].CFrame = f * roff[i]
					end
					for i = 1, 4 do
						crust[i].CFrame = f * CFrame.new((i % 2 == 0) and 1 or -1, 0.18, (i - 2.5) * 1.8) * CFrame.Angles(0, 0, math.pi / 2)
					end
					pad.CFrame = CFrame.new(st.pp) * CFrame.Angles(t * 3, t * 5, 0)
					curl.CFrame = pad.CFrame * CFrame.new(0.6, 0.7, 0.3)
					return true
				end, L)
				S.say(tray, "INCROSTATA!", CRUST, 0.6)
				local p0 = st.pp
				S.anim(0.4, function(a)
					st.pp = p0:Lerp(P + sd * 3 + UP * 1.3, a) + UP * (5 * 4 * a * (1 - a))
				end)
				local function passata(from, to, t, hit)
					local seen = {}
					local last = from
					S.anim(t, function(a)
						st.pp = from:Lerp(to, a)
						if hit and u.alive then
							S.sweep(u, last, st.pp, 2.2, 4 * k, { knock = 8, fx = fx, bag = rec }, seen)
						end
						last = st.pp
					end)
				end
				local A1, A2 = P + sd * 3 + UP * 1.3, P - sd * 3 + UP * 1.3
				S.seq({
					{ 0.4, function()
						S.warn(P, 3.6, 0.8, c)
						S.say(P + UP * 7, "SFREGA! SFREGA!", cS, 0.9)
						passata(A1, A2 + d * 0.8, 0.25, false)
					end },
					{ 0.68, function()
						passata(A2 + d * 0.8, A1 - d * 0.8, 0.25, false)
						S.fade(crust[1], 0.2)
					end },
					{ 0.96, function()
						passata(A1 - d * 0.8, A2, 0.25, false)
						S.fade(crust[2], 0.2)
						S.fx("poof", { c = CRUST, pos = P + UP, r = 2.5 })
					end },
					{ 1.25, function()
						passata(A2, A1, 0.22, true)
						S.fade(crust[3], 0.2)
					end },
					{ 1.5, function()
						passata(A1, A2, 0.22, true)
						S.fade(crust[4], 0.2)
						S.fx("poof", { c = CRUST, pos = P + UP, r = 2.5 })
					end },
					{ 1.8, function()
						if tray.Parent then
							tray.Color = SHINE
							tray.Reflectance = 0.6
						end
						S.show("sparkle", P + UP, { c = SHINE, n = 10 })
						S.say(tray, "GUARDA CHE LUCIDO!", SHINE, 0.7)
						S.anim(0.4, function(a)
							st.tilt = S.ease.out(a)
						end)
						S.warn(P, 3.8, 0.75, c)
					end },
					{ 2.55, function()
						if not u.alive then
							return
						end
						S.show("flash", P + UP * 3, { c = SHINE })
						S.show("label", P + UP * 6, { tx = "PLING!", c = SHINE, size = 1.3 })
						S.hit(u, P, 3.8, 5 * k, { knock = 10, stun = 1, fx = fx, bag = rec })
					end },
					{ 2.8, function()
						local from = st.pp
						local to = u.alive and (G.pos(u) + UP * 2) or from
						S.anim(0.7, function(a)
							st.pp = from:Lerp(to, a) + UP * (3 * math.abs(math.sin(a * math.pi * 3)))
						end)
						S.say(pad, "BOING! BOING!", cS, 0.6)
					end },
					{ 3.45, function()
						for _, p in ipairs({ tray, rims[1], rims[2], rims[3], rims[4], pad, curl }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "paglietta")
		end,
	}
end
