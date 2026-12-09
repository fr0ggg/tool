-- GESSETTO DA SARTA (stella S, strike): la X col gessetto e la batosta restano. In piu' un gessetto
-- triangolare gigante corre per terra attorno al nemico e disegna il CARTAMODELLO di una maglietta, con le
-- maniche e il colletto: "SEGNO QUI... E QUI..." (il disegno e' l'avviso). "TAGLIA PERFETTA!": la maglietta
-- disegnata si alza in piedi dal pavimento e lo sbalza su. Poi allarga le maniche, "PROVIAMOLA!", e le
-- richiude davanti a se' con un abbraccio a sorpresa: "CLAP!". Si ripiega per terra: "TAGLIA GIUSTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHALK = Color3.fromRGB(245, 245, 250)
	local BLUE = Color3.fromRGB(120, 180, 240)
	-- contorno della maglietta (x di lato, y verso l'alto della maglietta)
	local PTS = { { -2.5, -4 }, { 2.5, -4 }, { 2.5, 0.8 }, { 5, 0.3 }, { 5.6, 2.4 }, { 1.5, 3.4 }, { -1.5, 3.4 }, { -5.6, 2.4 }, { -5, 0.3 }, { -2.5, 0.8 } }

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or CHALK
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		-- la maglietta e' disegnata col collo verso di te e l'orlo dietro al nemico
		local function W(x, y)
			return P + sd * x - d * y + UP * 0.06
		end
		local L = 3.3
		local chalk = S.part({ shape = "Wedge", size = Vector3.new(0.5, 1.6, 1.6), color = cW, life = L })
		local lines = {}
		local n = #PTS
		S.say(P + UP * 6, "SEGNO QUI... E QUI...", cB, 0.9)
		S.warn(P, 5, 1.1, c)
		for i = 1, n do
			local a = W(PTS[i][1], PTS[i][2])
			local q = PTS[(i % n) + 1]
			local b = W(q[1], q[2])
			G.after((i - 1) * 0.09, function()
				if not S.alive(rec) then
					return
				end
				local ln = S.part({ size = Vector3.new(0.3, 0.08, 0.1), color = cW, neon = true, life = 1.4 })
				lines[i] = ln
				S.anim(0.09, function(t)
					local tip = a:Lerp(b, t)
					local len = math.max((tip - a).Magnitude, 0.1)
					ln.Size = Vector3.new(0.3, 0.08, len)
					if len > 0.11 then
						ln.CFrame = CFrame.lookAt((a + tip) / 2, tip)
					else
						ln.CFrame = CFrame.new(a)
					end
					chalk.CFrame = CFrame.lookAt(tip + UP * 0.8, tip + UP * 0.8 + (b - a)) * CFrame.Angles(0, math.pi / 2, 0)
				end)
			end, "gessetto tratto")
		end
		-- la maglietta: cerniera sull'orlo (dietro al nemico), ph = 0 stesa, 90 in piedi
		local Hm = P + d * 4
		local body, sl, collar
		local st = { ph = 0, cl = 0 }
		local function updir()
			return -d * math.cos(st.ph) + UP * math.sin(st.ph)
		end
		G.after(1.0, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.fade(chalk, 0.3)
			body = S.part({ size = Vector3.new(5, 6.8, 0.3), color = cW, mat = "Fabric", life = 2.2 })
			collar = S.part({ size = Vector3.new(2.6, 0.6, 0.35), color = cB, mat = "Fabric", life = 2.2 })
			sl = {}
			for i = 1, 2 do
				sl[i] = S.part({ size = Vector3.new(3, 2, 0.3), color = cW, mat = "Fabric", life = 2.2 })
			end
			S.loop(function()
				if not body.Parent then
					return false
				end
				local up = updir()
				local nz = sd:Cross(up)
				body.CFrame = CFrame.fromMatrix(Hm + up * 3.4 + UP * 0.1, sd, up)
				collar.CFrame = CFrame.fromMatrix(Hm + up * 6.7 - nz * 0.05 + UP * 0.1, sd, up)
				for i = 1, 2 do
					local s = (i == 1) and 1 or -1
					local th = st.cl
					local dv = sd * s * math.cos(th) - d * math.sin(th)
					local sh = Hm + sd * s * 2.5 + up * 5.6 + UP * 0.1
					sl[i].CFrame = CFrame.fromMatrix(sh + dv * 1.5, dv, up)
				end
				return S.alive(rec)
			end, 2.2)
			for i = 1, #lines do
				if lines[i] then
					S.fade(lines[i], 0.25)
				end
			end
			S.anim(0.25, function(a)
				st.ph = math.rad(90) * S.ease.back(a)
			end, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "TAGLIA PERFETTA!", c = cB, size = 1.2 })
				S.hit(u, P, 4.5, 5 * k, { knock = 8, up = 22, fx = item.fx, bag = rec })
			end)
		end, "gessetto maglietta")
		G.after(1.45, function()
			if not (S.alive(rec) and u.alive and body) then
				return
			end
			S.say(body, "PROVIAMOLA!", cB, 0.6)
			S.warn(P + d * 1.5, 3.8, 0.65, c)
			S.anim(0.3, function(a)
				st.cl = -0.5 * S.ease.out(a)
			end)
		end, "gessetto maniche")
		G.after(2.1, function()
			if not (S.alive(rec) and u.alive and body) then
				return
			end
			S.anim(0.14, function(a)
				st.cl = -0.5 + (math.rad(146) + 0.5) * a * a
			end, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + d * 1.5 + UP * 5, { tx = "CLAP!", c = cW, size = 1.3 })
				S.fx("poof", { c = cW, pos = P + d * 1.5 + UP * 3, r = 3 })
				S.hit(u, P + d * 1.5, 3.8, 7 * k, { knock = 10, stun = 0.7, fx = item.fx, bag = rec })
			end)
		end, "gessetto clap")
		G.after(2.6, function()
			if not body then
				return
			end
			S.say(P + UP * 5, "TAGLIA GIUSTA!", cB, 0.7)
			st.cl = 0
			S.anim(0.3, function(a)
				st.ph = math.rad(90) * (1 - a)
			end)
			S.fade(body, 0.5)
			S.fade(collar, 0.5)
			S.fade(sl[1], 0.5)
			S.fade(sl[2], 0.5)
		end, "gessetto fine")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "gessetto da sarta")
		end,
	}
end
