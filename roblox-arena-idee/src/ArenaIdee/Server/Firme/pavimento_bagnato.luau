-- PAVIMENTO BAGNATO (stella R, trap): il pavimento su cui si fa un volo all'indietro c'e' come sempre. In
-- piu' il CARTELLO GIALLO si anima: apre e chiude le sue due gambe e cammina fino al nemico, "ATTENZIONE!",
-- e gli si pianta davanti tutto fiero mentre sotto luccica la pozza: "PAVIMENTO BAGNATO!". Poi traballa,
-- "OH-OH..." (il cerchio avvisa)... e scivola proprio lui! Fa una capriola in aria e gli atterra addosso:
-- "TONK!". E da per terra: "AVEVO AVVISATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHINE = Color3.fromRGB(170, 225, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				if not e then
					return
				end
				local k = S.mul(item)
				local cY = item.colors[1] or Color3.fromRGB(255, 215, 30)
				local cK = item.colors[2] or Color3.fromRGB(30, 30, 30)
				local c = G.fxColor(item.fx, cY)
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.8
				local panels, marks = {}, {}
				for i = 1, 2 do
					panels[i] = S.part({ size = Vector3.new(2.6, 4.2, 0.2), color = cY, life = L })
					marks[i] = S.part({ size = Vector3.new(0.5, 1.6, 0.25), color = cK, life = L })
				end
				local cap = S.part({ size = Vector3.new(2.8, 0.4, 0.6), color = cK, life = L })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.2, 0.2), color = SHINE, neon = true, transp = 0.5, life = L })
				-- st.pos: punta del cartello; st.open: apertura delle gambe; st.pitch: capriola; st.roll: dondolio
				local st = { pos = S.ground(P - d * 12) + UP * 4, open = 0.3, pitch = 0, roll = 0, walk = false }
				S.loop(function(dt, t)
					if not cap.Parent then
						return false
					end
					local o = st.open
					if st.walk then
						o = 0.3 + math.sin(t * 16) * 0.2
					end
					local top = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(st.pitch, 0, st.roll)
					cap.CFrame = top
					for i = 1, 2 do
						local s = (i == 1) and -1 or 1
						local cf = top * CFrame.Angles(s * o, 0, 0) * CFrame.new(0, -2.1, 0)
						panels[i].CFrame = cf
						marks[i].CFrame = cf * CFrame.new(0, 0.3, s * 0.15)
					end
					return true
				end, L)
				S.say(st.pos + UP * 3, "ATTENZIONE!", cY, 0.7)
				-- cammina fino al nemico, con i saltelli
				st.walk = true
				local from = st.pos
				local to = S.ground(P - d * 3.2) + UP * 4
				S.anim(0.9, function(a)
					st.pos = from:Lerp(to, a) + UP * math.abs(math.sin(a * math.pi * 5)) * 0.8
					st.roll = math.sin(a * math.pi * 5) * 0.12
				end, function()
					st.walk = false
					st.roll = 0
					st.open = 0.32
					S.show("label", to + UP * 3, { tx = "PAVIMENTO BAGNATO!", c = cY, size = 0.9 })
					pool.CFrame = CFrame.new(S.ground(P - d * 1.5) + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
					S.anim(0.3, function(a)
						pool.Size = Vector3.new(0.12, 9 * a + 0.2, 9 * a + 0.2)
					end)
				end)
				S.seq({
					{ 1.25, function()
						S.say(to + UP * 3, "OH-OH...", cY, 0.6)
						S.warn(P, 3.8, 0.8, c)
						S.anim(0.75, function(a)
							st.roll = math.sin(a * 30) * 0.2 * a
						end)
					end },
					{ 2.05, function()
						-- scivola: capriola in aria fino a sdraiarsi sul nemico
						st.roll = 0
						local from2 = st.pos
						local to2 = P + UP * 0.6
						S.anim(0.45, function(a)
							st.pos = from2:Lerp(to2, a) + UP * (5 * 4 * a * (1 - a))
							st.pitch = -a * (math.pi * 2 + math.pi / 2)
							st.open = 0.32 * (1 - a) + 0.02
						end, function()
							S.show("label", P + UP * 5, { tx = "TONK!", c = cY, size = 1.4 })
							S.shake(P, 0.3)
							if S.alive(rec) and u.alive then
								local n, list = S.hit(u, P, 3.8, 10 * k, { knock = 14, stun = 0.6, fx = item.fx, bag = rec })
								for i = 1, n do
									S.status(list[i].u, "confuse", 1.5)
								end
							end
						end)
					end },
					{ 2.75, function()
						S.say(P + UP * 3, "AVEVO AVVISATO!", cK, 0.8)
					end },
					{ 3.3, function()
						for _, p in ipairs({ panels[1], panels[2], marks[1], marks[2], cap, pool }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "pavimento_bagnato")
		end,
	}
end
