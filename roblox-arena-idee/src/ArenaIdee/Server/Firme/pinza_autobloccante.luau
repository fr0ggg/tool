-- PINZA AUTOBLOCCANTE (stella Q, summon): la pinza corre da sola e si aggancia come sempre. Ogni tanto
-- pero' si ferma, addenta un DADO gigante e gira la sua vitina: "CRIC... CRIC... CLAC!", bloccata.
-- Poi tira la levetta di sgancio, "SGANCIO!", e la molla scaglia il dado come una fionda: rimbalza
-- "TONG!" sul nemico, poi "TONG!" piu' in la' (ogni rimbalzo ha il suo cerchio), e alla fine gira su se'
-- stesso come una moneta, "DLIN DLIN DLIN...", e crolla di piatto: "DLONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NUT = Color3.fromRGB(175, 180, 190)
	local BLUE = Color3.fromRGB(40, 90, 200)

	local function sling(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BLUE
		local cN = item.colors[2] or NUT
		local c = G.fxColor(item.fx, cB)
		S.hold(me, 2.4)
		local M = G.pos(me)
		local d = G.flatDir(M, G.pos(t))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local life = 3.4
		local nut = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.6, 2.6), color = cN, mat = "Metal", life = life })
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(1.05, 1.1, 1.1), color = Color3.fromRGB(40, 40, 45), life = life })
		local screw = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.6, 0.6), color = cB, mat = "Metal", life = 1.5 })
		local lever = S.part({ size = Vector3.new(0.3, 0.3, 1.8), color = Color3.fromRGB(230, 60, 50), life = 1.5 })
		local st = { at = M + d * 2.4 + UP * 1.5, roll = 0, tilt = 0, flat = false, screwA = 0, lever = 0 }
		S.loop(function(dt)
			if not nut.Parent then
				return false
			end
			local cf = S.face(st.at, d) * CFrame.Angles(0, st.roll, 0) * CFrame.Angles(0, 0, st.tilt)
			if st.flat then
				cf = CFrame.new(st.at) * CFrame.Angles(0, 0, math.pi / 2)
			end
			nut.CFrame = cf
			hole.CFrame = cf
			if screw.Parent then
				local back = M - d * 2.2 + UP * 1.5
				screw.CFrame = S.face(back, d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.screwA, 0, 0)
				lever.CFrame = S.face(M - d * 1.2 + UP * 2.4, d) * CFrame.Angles(st.lever, 0, 0)
			end
			return true
		end, life)
		local function toss(a, b, time, arc)
			S.anim(time, function(x, dt)
				st.at = a:Lerp(b, x) + UP * arc * 4 * x * (1 - x)
				st.roll = st.roll + dt * 12
			end)
		end
		S.say(model, "DADO DA QUARANTA!", cB, 0.6)
		local clicks = { { 0.2, "CRIC..." }, { 0.45, "CRIC..." }, { 0.7, "CLAC!" } }
		for i = 1, 3 do
			S.seq({ { clicks[i][1], function()
				st.screwA = st.screwA + 1.6
				S.show("label", M + UP * (4 + i * 0.4), { tx = clicks[i][2], c = cB, size = 0.6 + i * 0.1 })
			end } })
		end
		local P1, P2, dir2
		S.seq({
			{ 0.75, function()
				if not (t.alive and S.alive(rec)) then
					return
				end
				P1 = S.ground(G.pos(t))
				S.warn(P1, 3, 0.6, c)
			end },
			{ 1.05, function()
				if not P1 then
					return
				end
				st.lever = -0.9
				S.say(model, "SGANCIO!", cB, 0.5)
				toss(st.at, P1 + UP * 1.3, 0.3, 3)
			end },
			{ 1.35, function()
				if not (P1 and S.alive(rec)) then
					return
				end
				S.show("label", P1 + UP * 5, { tx = "TONG!", c = cN, size = 0.9 })
				S.hit(me, P1, 3, 4 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = rec })
				dir2 = G.flatDir(M, P1)
				if dir2.Magnitude < 0.1 then
					dir2 = d
				end
				P2 = S.ground((t.alive and G.pos(t) or P1) + dir2 * 1.5)
				S.warn(P2, 4.5, 0.6, c)
				toss(P1 + UP * 1.3, P2 + UP * 1.3, 0.55, 4)
			end },
			{ 1.95, function()
				if not (P2 and S.alive(rec)) then
					return
				end
				S.show("label", P2 + UP * 5, { tx = "TONG!", c = cN, size = 1 })
				S.hit(me, P2, 4.5, 5 * k, { knock = 8, stun = 0.3, fx = item.fx, bag = rec })
				S.warn(P2, 4.5, 0.75, c)
				S.say(P2 + UP * 4, "DLIN DLIN DLIN...", cN, 0.7)
				S.anim(0.7, function(a, dt)
					st.roll = st.roll + dt * 18
					st.tilt = 0.9 * a
					st.at = P2 + UP * (1.3 - 0.6 * a) + Vector3.new(math.cos(st.roll * 0.4), 0, math.sin(st.roll * 0.4)) * 1.6 * (1 - a)
				end)
			end },
			{ 2.7, function()
				if not (P2 and S.alive(rec)) then
					return
				end
				st.flat = true
				st.at = P2 + UP * 0.5
				S.show("label", P2 + UP * 5, { tx = "DLONG!", c = cB, size = 1.3 })
				S.fx("thud", { pos = P2, r = 4.5 })
				S.show("ring", P2 + UP * 0.5, { c = cN, c2 = cB, r = 5, n = 2 })
				S.hit(me, P2, 4.5, 6 * k, { knock = 16, up = 8, fx = item.fx, bag = rec })
				S.fade(nut, 0.5)
				S.fade(hole, 0.5)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.4,
				fn = function(me, t)
					return sling(me, t, rec)
				end,
			}
		end,
	}
end
