-- BICI A NOLEGGIO (stella Q, mount): pedali via sulla bici condivisa come sempre. Ogni tanto inchioda,
-- "REGOLA LA SELLA!", e la sella comincia ad alzarsi... e ad alzarsi... il cannotto si allunga come un
-- periscopio e si piega fin sopra il nemico (il cerchio e' l'avviso). "TROPPO ALTA!": la sella picchia giu'
-- tre volte come un picchio, "TOC! TOC! TOC!", poi rientra di colpo con un "CLIC! REGOLATA".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local SEAT = Color3.fromRGB(35, 35, 40)

	local function saddle(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or Color3.fromRGB(60, 180, 90)
		local c = G.fxColor(item.fx, cG)
		S.hold(me, 2.8)
		local h = S.height(model)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local L = 2.9
		local S0 = A + UP * h * 0.8
		local post1 = S.part({ size = Vector3.new(0.5, 0.5, 1), color = STEEL, mat = "Metal", life = L })
		local post2 = S.part({ size = Vector3.new(0.45, 0.45, 1), color = STEEL, mat = "Metal", life = L })
		local seat = S.part({ size = Vector3.new(1.4, 0.6, 2.4), color = SEAT, life = L })
		local lever = S.part({ size = Vector3.new(0.3, 0.3, 1), color = cG, life = L })
		local st = { up = 0.3, bend = 0, peck = 0 }
		local K = S0
		local function seg(part, a, b, w)
			local v = b - a
			part.Size = Vector3.new(w, w, math.max(0.3, v.Magnitude))
			if Vector3.new(v.X, 0, v.Z).Magnitude < 0.05 then
				part.CFrame = CFrame.new((a + b) / 2) * CFrame.Angles(math.pi / 2, 0, 0)
			else
				part.CFrame = CFrame.lookAt((a + b) / 2, b)
			end
		end
		S.loop(function()
			if not seat.Parent then
				return false
			end
			K = S0 + UP * st.up
			local over = P + UP * (5 - 3.6 * st.peck)
			local tip = K:Lerp(over, st.bend) + UP * math.sin(st.bend * math.pi) * 3
			seg(post1, S0, K, 0.5)
			seg(post2, K, tip, 0.45)
			seat.CFrame = S.face(tip + UP * 0.3, d)
			lever.CFrame = CFrame.new(S0 + UP * 0.3) * S.face(Vector3.new(), d) * CFrame.Angles(0, math.pi / 2, 0)
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "REGOLA LA SELLA!", cG, 0.7)
		S.anim(0.6, function(a)
			st.up = 0.3 + 8 * S.ease.out(a)
		end, function()
			S.anim(0.5, function(a)
				st.bend = S.ease.inOut(a)
			end)
		end)
		S.seq({ { 0.8, function()
			S.warn(P, 3.5, 0.75, c)
			S.say(P + UP * 7, "TROPPO ALTA!", cG, 0.6)
		end } })
		local function peck(t0, dmg, last)
			G.after(t0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.12, function(a)
					st.peck = a
				end, function()
					S.show("label", P + UP * 5, { tx = "TOC!", c = cG, size = last and 1.2 or 0.8 })
					S.hit(me, P, 3.5, dmg * k, { knock = last and 14 or 4, up = last and 6 or 0, stun = last and 0.4 or 0, fx = item.fx, bag = rec })
					S.anim(0.18, function(a)
						st.peck = 1 - a
					end)
				end)
				if not last then
					S.warn(P, 3.5, 0.5, c)
				end
			end, "bici sella")
		end
		peck(1.45, 4, false)
		peck(1.85, 4, false)
		peck(2.25, 7, true)
		S.seq({ { 2.55, function()
			S.anim(0.2, function(a)
				st.bend = 1 - a
				st.up = 8.3 * (1 - a) + 0.3
			end, function()
				S.say(model, "CLIC! REGOLATA", cG, 0.5)
				S.fade(post1, 0.15)
				S.fade(post2, 0.15)
				S.fade(seat, 0.15)
				S.fade(lever, 0.15)
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 26,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return saddle(me, t, rec)
				end,
			}
		end,
	}
end
