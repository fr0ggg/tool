-- AUTORIPARAZIONE (stella N, buff): ti ripari e ti corazzi come sempre. In piu' dalla schiena spuntano
-- quattro braccetti meccanici con chiave inglese e saldatore che ti sistemano le ammaccature, "TIC TIC
-- BZZT!". Ogni colpo che prendi fa saltare via una vite, e loro la raccolgono. Alla fine, come in ogni
-- riparazione che si rispetti, "AVANZANO SEMPRE DELLE VITI!": le lanciano tutte addosso al nemico
-- (il cerchio e' l'avviso). Poi lucidano: "COME NUOVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local GREEN = Color3.fromRGB(60, 255, 140)
	local SPARK = Color3.fromRGB(255, 230, 120)
	local MAXV = 6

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
			local k = S.mul(item)
			local cS = item.colors[1] or STEEL
			local cN = item.colors[2] or GREEN
			local c = G.fxColor(item.fx, cN)
			local L = 3.6
			local arms, tips = {}, {}
			for i = 1, 4 do
				arms[i] = S.part({ size = Vector3.new(0.25, 0.25, 1.8), color = cS, mat = "Metal", life = L })
				tips[i] = S.part({ size = Vector3.new(0.5, 0.5, 0.5), color = (i % 2 == 0) and cN or cS, neon = (i % 2 == 0), life = L })
			end
			local st = { screws = 3, on = true }
			S.loop(function(dt, t)
				if not (arms[1].Parent and u.alive and u.root) then
					return false
				end
				local back = u.root.CFrame * CFrame.new(0, 0.8, 0.9)
				for i = 1, 4 do
					local sx = (i <= 2) and 1 or -1
					local sy = (i % 2 == 0) and 0.6 or -0.4
					local wig = st.on and math.sin(t * 16 + i * 1.7) * 0.6 or 0
					local cf = back * CFrame.new(sx * 0.6, sy, 0) * CFrame.Angles(wig * 0.5, sx * (2.3 + wig), 0) * CFrame.new(0, 0, -0.9)
					arms[i].CFrame = cf
					tips[i].CFrame = cf * CFrame.new(0, 0, -1)
				end
				return true
			end, L)
			S.say(u.model, "TIC TIC BZZT!", cN, 0.8)
			S.show("sparkle", u.model, { c = SPARK, n = 10 })
			-- ogni colpo preso: una vite salta via e i braccetti la raccolgono
			local stop = S.onHurt(u, function()
				if st.screws < MAXV then
					st.screws = st.screws + 1
					S.show("props", u.model, { mode = "cyl", c = cS, n = 2, size = 0.3 })
				end
			end, 1.6)
			G.after(1.5, function()
				stop()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				st.on = false
				S.say(u.model, "AVANZANO SEMPRE DELLE VITI!", cS, 1.2)
				S.warn(P, 3.5, 1.5, c)
				local n = st.screws
				for i = 1, n do
					G.after(0.35 + (i - 1) * 0.1, function()
						if not (S.alive(rec) and u.alive and u.root) then
							return
						end
						local screw = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.35, 0.35), color = cS, mat = "Metal", life = 1 })
						local from = tips[((i - 1) % 4) + 1].Position
						local to = P + UP * 1.5 + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 2
						S.fly(screw, from, to, 0.55, 5, function()
							if screw.Parent then
								S.fade(screw, 0.3)
							end
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", to + UP * 3, { tx = "TOC!", c = cS, size = 0.6 })
							S.hit(u, P, 3.5, 2 * k, { knock = 6, stun = 0.2, fx = item.fx, bag = rec })
						end, 3)
					end, "autoriparazione vite")
				end
				G.after(1.4 + n * 0.1, function()
					if not u.alive then
						return
					end
					st.on = true
					S.show("sparkle", u.model, { c = cN, n = 14 })
					S.say(u.model, "COME NUOVO!", cN, 0.8)
				end, "autoriparazione lucido")
			end, "autoriparazione lancio")
		end,
	}
end
