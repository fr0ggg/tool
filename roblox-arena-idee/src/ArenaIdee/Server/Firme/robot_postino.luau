-- ROBOT POSTINO (stella N, throw): la lettera che trova sempre il destinatario resta. In piu' il robot
-- postino decide di spedire il NEMICO: un FRANCOBOLLO gigante vola e gli si appiccica addosso, "AFFRANCATO!",
-- poi il robot gli passa sopra il lettore: una riga rossa scorre su e giu', "BIP! DESTINAZIONE: LONTANO!".
-- Dal cielo scende il tubo trasparente della POSTA PNEUMATICA (il cerchio avvisa): "FSSSHHT!", lo risucchia
-- su per il tubo e lo spara via. "SPEDITO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 205, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local INK = Color3.fromRGB(30, 30, 60)
	local GLASS = Color3.fromRGB(170, 220, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cY)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 16))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.5
				local face = CFrame.lookAt(P + UP * 3 - d * 1.4, P + UP * 3 - d * 3)
				local paper = S.part({ size = Vector3.new(3.4, 4, 0.15), color = cW, life = L })
				local pic = S.part({ size = Vector3.new(2.6, 3.2, 0.2), color = cY, life = L })
				local sun = S.part({ shape = "Ball", size = Vector3.new(1, 1, 0.3), color = Color3.fromRGB(240, 90, 60), life = L })
				local st = { pos = me + UP * 5, spin = 0 }
				S.loop(function()
					if not paper.Parent then
						return false
					end
					local cf = CFrame.new(st.pos) * (face - face.Position) * CFrame.Angles(0, 0, st.spin)
					paper.CFrame = cf
					pic.CFrame = cf * CFrame.new(0, 0, -0.05)
					sun.CFrame = cf * CFrame.new(0.5, 0.6, -0.15)
					return true
				end, L)
				local side = Vector3.new(-d.Z, 0, d.X)
				local bot = S.prop("biped", "robot", { cY, cW, INK }, 3.6)
				S.place(bot, S.face(S.ground(me + side * 3.5) + UP * 1.8, d))
				S.remove(bot, L)
				S.pose(bot, "ArmR", CFrame.Angles(math.rad(-120), 0, 0), 0.2)
				S.say(bot, "RACCOMANDATA!", cY, 0.7)
				S.warn(P, 3, 0.6, c)
				local p0 = st.pos
				S.anim(0.55, function(a)
					st.pos = p0:Lerp(face.Position, a) + UP * math.sin(a * math.pi) * 3
					st.spin = (1 - a) * math.pi * 3
				end)
				local tube = S.part({ shape = "Cylinder", size = Vector3.new(30, 7, 7), color = GLASS, transp = 0.6, life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 7.6, 7.6), color = Color3.fromRGB(120, 125, 135), mat = "Metal", life = L })
				local tube0 = { y = 60 }
				S.loop(function()
					if not tube.Parent then
						return false
					end
					tube.CFrame = CFrame.new(P + UP * (tube0.y + 15)) * CFrame.Angles(0, 0, math.pi / 2)
					rim.CFrame = CFrame.new(P + UP * (tube0.y + 0.4)) * CFrame.Angles(0, 0, math.pi / 2)
					return true
				end, L)
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "AFFRANCATO!", c = cY })
						S.hit(u, P, 3, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local scan = S.part({ size = Vector3.new(4.6, 0.12, 0.12), color = Color3.fromRGB(255, 40, 40), neon = true, life = 0.7 })
						S.anim(0.6, function(a)
							if scan.Parent then
								scan.CFrame = face * CFrame.new(0, math.sin(a * math.pi * 2) * 2.2, -0.35)
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 8, { tx = "BIP! DESTINAZIONE: LONTANO!", c = Color3.fromRGB(255, 60, 60), size = 0.8 })
							S.hit(u, P, 3, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
						end)
						S.pose(bot, "ArmL", CFrame.Angles(math.rad(-90), 0, 0), 0.15)
						S.say(P + UP * 9, "POSTA PNEUMATICA!", GLASS, 0.9)
						S.warn(P, 4, 1.0, GLASS)
						S.anim(0.6, function(a)
							tube0.y = 60 * (1 - S.ease.out(a))
						end)
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "FSSSHHT!", c = GLASS, size = 1.2 })
						S.show("ring", P + UP, { c = GLASS, r = 4 })
						S.show("smoke", P + UP * 2, { c = WHITE, n = 6 })
						S.hit(u, P, 4, 10 * k, { knock = 6, up = 60, fx = item.fx, bag = rec })
						local p1 = st.pos
						S.anim(0.4, function(a)
							st.pos = p1 + UP * 30 * a * a
						end)
					end },
					{ 2.4, function()
						S.show("label", P + UP * 12, { tx = "SPEDITO!", c = cY, size = 1.2 })
						S.say(bot, "FIRMI QUI... ah, e' partito.", cW, 0.8)
						S.anim(0.6, function(a)
							tube0.y = 60 * a * a
						end)
					end },
				})
			end, "robot postino")
		end,
	}
end
