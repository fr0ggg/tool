-- FOTOCOPIA (stella K, summon): le tre copie sbiadite di te che fanno da esca restano, e ognuna giura
-- "SONO L'ORIGINALE!". In piu' sopra il nemico si apre il VETRO di una fotocopiatrice gigante: la barra
-- di luce verde gli passa sopra avanti e indietro, "BZZ... BZZ...", pizzicandolo (cerchio d'avviso).
-- Al terzo passaggio la macchina si inceppa, la spia diventa rossa, "INCEPPATA!", trema e fumiga... e
-- sputa fuori di colpo una raffica di fogli che lo spazza via: "CARTA!!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(170, 210, 230)
	local FRAME = Color3.fromRGB(210, 210, 215)
	local LIGHT = Color3.fromRGB(120, 255, 140)
	local RED = Color3.fromRGB(255, 60, 50)
	local PAPER = Color3.fromRGB(250, 250, 245)

	local function scan(rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and u.root) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cL = G.fxColor(item.fx, LIGHT)
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local L = 3.4
		local top = S.face(P + UP * 7, d)
		local frame = S.part({ size = Vector3.new(7.4, 0.5, 9.4), color = item.colors[2] or FRAME, transp = 0.1, life = L })
		local glass = S.part({ size = Vector3.new(6.4, 0.55, 8.4), color = GLASS, transp = 0.45, mat = "Glass", life = L })
		local bar = S.part({ size = Vector3.new(6.4, 0.35, 0.6), color = cL, neon = true, life = L })
		local glow = S.part({ size = Vector3.new(6, 0.08, 1.4), color = cL, neon = true, transp = 0.55, life = L })
		local lamp = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cL, neon = true, life = L })
		local st = { z = -3.8, y = 14, shake = 0 }
		S.loop(function(dt, t)
			if not glass.Parent then
				return false
			end
			local cf = top * CFrame.new(math.sin(t * 45) * st.shake, st.y - 7, 0)
			frame.CFrame = cf * CFrame.new(0, 0.05, 0)
			glass.CFrame = cf
			bar.CFrame = cf * CFrame.new(0, -0.45, st.z)
			local gp = (top * CFrame.new(0, 0, st.z)).Position
			glow.CFrame = S.face(Vector3.new(gp.X, P.Y + 0.08, gp.Z), d)
			lamp.CFrame = cf * CFrame.new(3.4, 0.5, 4.4)
			return true
		end, L)
		S.anim(0.4, function(a)
			st.y = 14 - 7 * S.ease.out(a)
		end)
		S.warn(P, 4, 2, cL)
		-- tre passaggi della barra
		for i = 1, 3 do
			G.after(0.55 + (i - 1) * 0.5, function()
				if not glass.Parent then
					return
				end
				local from, to = st.z, -st.z
				S.anim(0.5, function(a)
					st.z = from + (to - from) * S.ease.inOut(a)
				end)
				S.say(P + UP * 9, i < 3 and "BZZ..." or "BZZ... ZZ...", cL, 0.4)
			end, "fotocopia passa")
			G.after(0.8 + (i - 1) * 0.5, function()
				if S.alive(rec) and u.alive then
					S.hit(u, P, 4, 1.8 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = rec })
				end
			end, "fotocopia luce")
		end
		-- si inceppa
		G.after(2.05, function()
			if not glass.Parent then
				return
			end
			lamp.Color = RED
			bar.Color = RED
			glow.Color = RED
			st.shake = 0.35
			S.show("label", P + UP * 10, { tx = "INCEPPATA!", c = RED, size = 1 })
			S.show("smoke", P + UP * 7, { c = Color3.fromRGB(90, 90, 95), n = 6 })
			S.warn(P, 4.5, 0.6, RED)
		end, "fotocopia inceppata")
		G.after(2.65, function()
			st.shake = 0
			S.fade(frame, 0.4)
			S.fade(glass, 0.4)
			S.fade(bar, 0.3)
			S.fade(glow, 0.3)
			S.fade(lamp, 0.3)
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.show("label", P + UP * 8, { tx = "CARTA!!", c = item.colors[1] or PAPER, size = 1.4 })
			S.show("props", P + UP * 5, { c = PAPER, n = 12, mode = "wedge" })
			S.fx("poof", { c = PAPER, pos = P + UP * 3, r = 5 })
			S.hit(u, P, 4.5, 7 * k, { knock = 26, up = 10, fx = item.fx, bag = rec })
		end, "fotocopia carta")
	end

	return {
		onSpawn = function(rec)
			for i = 1, #rec.units do
				local b = rec.units[i]
				G.after(0.2 + i * 0.25, function()
					if b.alive and b.model and b.model.Parent then
						S.say(b.model, "SONO L'ORIGINALE!", Color3.fromRGB(120, 120, 130), 0.9)
					end
				end, "fotocopia copia")
			end
			G.after(0.4, function()
				scan(rec)
			end, "fotocopia")
		end,
	}
end
