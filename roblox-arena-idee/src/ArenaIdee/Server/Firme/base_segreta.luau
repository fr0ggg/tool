-- BASE SEGRETA (stella Q, build): il rifugio degli eroi spunta da terra con le torrette come sempre. Ma ogni
-- base segreta ha un'entrata nascosta: accanto al nemico sbuca un MASSO qualunque... che si apre come uno
-- sportello e mostra una tastiera luminosa: "PAROLA D'ORDINE?" (il cerchio e' l'avviso). Il nemico non la
-- sa: "ERRATA!", e il masso salta su e gli ricade addosso, "TONF!". "ULTIMO TENTATIVO...": "ERRATA!",
-- secondo salto ancora piu' alto, "STRA-TONF!". Poi il masso torna sotto terra brontolando: "ACCESSO NEGATO.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(125, 120, 115)
	local BLUE = Color3.fromRGB(60, 170, 255)
	local RED = Color3.fromRGB(255, 60, 60)
	local GREEN = Color3.fromRGB(90, 230, 120)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cRock = item.colors[1] or ROCK
			local cKey = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, RED)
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
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = S.ground(P + side * 4.5)
				local L = 3.9
				local rock = S.part({ shape = "Ball", size = Vector3.new(3.6, 3, 3.6), color = cRock, mat = "Slate", life = L })
				local bump = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.4, 1.6), color = cRock, mat = "Slate", life = L })
				local door = S.part({ size = Vector3.new(1.6, 1.6, 0.3), color = cRock, mat = "Slate", life = L })
				local pad = S.part({ size = Vector3.new(1.3, 1.3, 0.1), color = cKey, neon = true, life = L })
				local st = { pos = B + UP * -3, open = 0, keyC = cKey, spin = 0 }
				S.loop(function(dt, t)
					if not rock.Parent then
						return false
					end
					local look = Vector3.new(P.X, st.pos.Y, P.Z)
					if (look - st.pos).Magnitude < 0.2 then
						look = st.pos - side
					end
					local cf = CFrame.lookAt(st.pos + UP * 1.5, look + UP * 1.5) * CFrame.Angles(st.spin, 0, 0)
					rock.CFrame = cf
					bump.CFrame = cf * CFrame.new(0.9, 1.1, 0.6)
					door.CFrame = cf * CFrame.new(-0.8, 0, -1.6) * CFrame.Angles(0, -st.open * 1.9, 0) * CFrame.new(0.8, 0, 0)
					pad.CFrame = cf * CFrame.new(0, 0, -1.5)
					local blink = (math.floor(t * 8) % 2 == 0) and 1 or 0.6
					pad.Color = st.keyC:Lerp(Color3.new(0, 0, 0), 1 - blink)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.pos = B + UP * (-3 * (1 - S.ease.out(a)))
				end)
				G.after(0.3, function()
					S.anim(0.3, function(a)
						st.open = a
					end)
					S.say(B + UP * 4.5, "PAROLA D'ORDINE?", cKey, 0.8)
					S.show("label", B + UP * 6.5, { tx = "* * * *", c = cKey, size = 0.8 })
					S.warn(P, 3.6, 0.9, c)
				end, "base masso")
				-- un salto del masso sul nemico
				local function hop(t0, arc, dmg, word, last)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive and rock.Parent) then
							return
						end
						st.keyC = RED
						S.show("label", B + UP * 5.5, { tx = "ERRATA!", c = RED, size = 1 })
						local from = st.pos
						S.anim(0.4, function(a)
							st.pos = from:Lerp(P, a) + UP * (arc * 4 * a * (1 - a))
							st.spin = a * math.pi * 2
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							st.spin = 0
							S.show("label", P + UP * 6.5, { tx = word, c = cRock, size = last and 1.4 or 1.1 })
							S.fx("thud", { pos = P, r = 3.5 })
							S.shake(P, last and 1.2 or 0.7)
							S.hit(u, P, 3.6, dmg * k, { knock = last and 18 or 6, up = last and 10 or nil, stun = 0.5, fx = item.fx, bag = rec })
							S.anim(0.35, function(a)
								st.pos = P:Lerp(B, a) + UP * (3 * math.sin(a * math.pi))
							end)
						end)
					end, "base salto")
				end
				hop(0.9, 7, 6, "TONF!", false)
				G.after(1.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.keyC = cKey
					S.say(B + UP * 4.5, "ULTIMO TENTATIVO...", cKey, 0.6)
					S.warn(P, 3.6, 0.75, c)
				end, "base ultimo")
				hop(2.1, 12, 9, "STRA-TONF!", true)
				G.after(3.1, function()
					if not rock.Parent then
						return
					end
					st.keyC = GREEN
					st.open = 0
					S.say(B + UP * 4, "ACCESSO NEGATO.", RED, 0.6)
					local from = st.pos
					S.anim(0.5, function(a)
						st.pos = from + UP * (-4 * a)
					end)
				end, "base via")
			end, "base_segreta")
		end,
	}
end
