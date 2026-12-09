-- ROBOT DISTRIBUTORE (stella R, summon): il distributore che cammina e lancia lattine resta. Ogni tanto pero'
-- sul vetro compare "SPUNTINO A SORPRESA!": la spirale gira, la MAXI MERENDA avanza... e resta INCASTRATA
-- li' in bilico. Il robot ci pensa su, poi da' un gran SCOSSONE saltando sul posto (il cerchio sotto il
-- nemico avvisa): dallo sportello schizzano fuori gli spuntini buffi, uno vola a te e ti rimette in forze,
-- gli altri rimbalzano in testa al nemico, e per ultima casca giu' anche la merenda incastrata: "SBONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(170, 230, 255)
	local SNACKS = {
		{ "Block", Vector3.new(1, 1, 1), Color3.fromRGB(120, 230, 90), "CUBETTO GOMMOSO!" },
		{ "Cylinder", Vector3.new(0.5, 1.4, 1.4), Color3.fromRGB(200, 140, 70), "CIAMBELLA ELASTICA!" },
		{ "Ball", Vector3.new(1.2, 1.2, 1.2), Color3.fromRGB(255, 140, 200), "BIGNE' RIMBALZINO!" },
	}

	local function surprise(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local u = S.owner(rec)
		local cR = item.colors[1] or Color3.fromRGB(220, 50, 50)
		local c = G.fxColor(item.fx, GLASS)
		S.hold(me, 3.4)
		local h = S.height(model)
		local rad = math.clamp(me.radius or 1.5, 1, 3)
		local L = 3.5
		local coil = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.9, 0.9), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = L })
		local big = S.part({ size = Vector3.new(1.8, 1.2, 0.6), color = Color3.fromRGB(255, 190, 60), life = L })
		local st = { spin = 0, v = 0, push = 0, tilt = 0, jump = 0, shake = 0 }
		S.loop(function(dt, tt)
			if not (coil.Parent and me.alive and model.Parent) then
				return false
			end
			st.spin = st.spin + dt * st.v
			local base = S.face(me.pos, me.facing or Vector3.new(0, 0, -1))
			base = base * CFrame.new(math.sin(tt * 50) * 0.2 * st.shake, st.jump, 0)
			coil.CFrame = base * CFrame.new(0, h * 0.62, -rad - 0.3) * CFrame.Angles(0, 0, st.spin)
			if big.Parent and big.Transparency < 1 then
				big.CFrame = base * CFrame.new(0, h * 0.62 + 0.9, -rad - 0.4 - st.push) * CFrame.Angles(st.tilt, 0, 0.1 * math.sin(tt * 6))
			end
			return true
		end, L)
		S.show("holo", model, { tx = "SPUNTINO A SORPRESA!", c = c, dur = 1 })
		S.say(model, "BIP! SCELGO IO...", cR, 0.6)
		st.v = 6
		S.anim(0.7, function(a)
			st.push = 1.2 * a
			st.tilt = 0.7 * a
		end)
		local P
		S.seq({
			{ 0.8, function()
				st.v = 0
				S.say(model, "...INCASTRATA?!", cR, 0.7)
				S.show("glyphs", big.Position, { tx = "?!", c = cR, n = 4, r = 1, dur = 0.6, mode = "rise" })
			end },
			{ 1.2, function()
				if not (me.alive and S.alive(rec) and t.alive) then
					return
				end
				P = S.ground(G.pos(t))
				local d = G.flatDir(me.pos, P)
				if d.Magnitude > 0.01 then
					me.facing = d
				end
				S.warn(P, 3.5, 0.75, cR)
				S.say(model, "SCOSSONE!", cR, 0.7)
				S.anim(0.6, function(a)
					st.jump = 3 * math.sin(a * math.pi)
					st.shake = 1
				end, function()
					st.jump = 0
					S.shake(me.pos, 1)
					S.show("label", me.pos + UP * (h + 2), { tx = "TUNK!", c = cR, size = 0.9 })
				end)
			end },
		})
		for i = 0, 3 do
			G.after(1.85 + i * 0.22, function()
				if not (P and me.alive and S.alive(rec)) then
					return
				end
				local mouth = me.pos + UP * (h * 0.3) + (me.facing or Vector3.new(0, 0, -1)) * (rad + 0.5)
				local s = SNACKS[(i % 3) + 1]
				local p = S.part({ shape = s[1], size = s[2], color = s[3], life = 2 })
				if i == 0 then
					if u and u.alive then
						S.fly(p, mouth, G.pos(u) + UP, 0.45, 4, function()
							if u.alive then
								G.heal(u, 8 * k, me)
								S.say(u.model or G.pos(u), "SPUNTINO PER TE!", s[3], 0.6)
							end
							S.fade(p, 0.3)
						end, 1)
					end
					return
				end
				S.fly(p, mouth, P + UP * 1.5, 0.45, 5, function()
					S.show("label", P + UP * (3 + i), { tx = s[4], c = s[3], size = 0.7 })
					S.hit(me, P, 3.5, 3 * k, { knock = 6, up = 4, fx = item.fx, bag = rec })
					S.fly(p, P + UP * 1.5, S.ground(P + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4))) + UP * 0.5, 0.4, 3, function()
						S.fade(p, 0.3)
					end)
				end, 1)
			end, "distributore spuntino")
		end
		S.seq({
			{ 2.4, function()
				if P then
					S.warn(P, 3.5, 0.55, Color3.fromRGB(255, 190, 60))
				end
			end },
			{ 2.5, function()
				if not (P and big.Parent and me.alive) then
					return
				end
				local from = big.Position
				st.push = 0
				big.Transparency = 0.01
				S.fly(big, from, P + UP * 1.2, 0.45, 7, function()
					if S.alive(rec) then
						S.show("label", P + UP * 6, { tx = "SBONK! MAXI MERENDA!", c = Color3.fromRGB(255, 190, 60), size = 1.2 })
						S.hit(me, P, 3.5, 7 * k, { knock = 12, up = 14, stun = 0.6, fx = item.fx, bag = rec })
					end
					S.fade(big, 0.5)
				end, 2)
			end },
			{ 3.2, function()
				S.say(model, "GRAZIE E ARRIVEDERCI!", c, 0.6)
				S.fade(coil, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.4,
				fn = function(me, t)
					return surprise(me, t, rec)
				end,
			}
		end,
	}
end
