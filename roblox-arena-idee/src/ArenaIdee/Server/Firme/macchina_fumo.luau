-- MACCHINA DEL FUMO (stella M, aura): la nebbia densa da concerto che fa brancolare i nemici resta. In piu'
-- accanto al nemico arriva su due rotelle la macchina del fumo di scena, tossisce "COF COF!" e lo avvolge.
-- Dalla nebbia spunta di colpo un MOSTRO DI CARTONE con gli occhioni sul bastone: "BU!". Poi la macchina si
-- surriscalda, "TROPPO FUMO!", salta il coperchio e spara un enorme sbuffo che lo spazza via: "PUFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BODY = Color3.fromRGB(45, 45, 52)
	local FOG = Color3.fromRGB(200, 200, 210)
	local CARD = Color3.fromRGB(150, 90, 200)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function fogShow(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BODY
		local cF = G.fxColor(item.fx, item.colors[2] or FOG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local st = { x = 13, shake = 0, card = -6 }
		local body = S.part({ size = Vector3.new(3, 2, 2.4), color = cB, mat = "Metal", life = L })
		local nozzle = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.9, 0.9), color = Color3.fromRGB(160, 160, 170), mat = "Metal", life = L })
		local lid = S.part({ size = Vector3.new(3.1, 0.3, 2.5), color = Color3.fromRGB(220, 60, 50), life = L })
		local w1 = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = Color3.fromRGB(20, 20, 20), life = L })
		local w2 = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = Color3.fromRGB(20, 20, 20), life = L })
		local card = S.part({ size = Vector3.new(4, 4.4, 0.25), color = CARD, mat = "Cardboard", life = L })
		local eyes = {
			S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 0.5), color = WHITE, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 0.5), color = WHITE, life = L }),
		}
		local stick = S.part({ size = Vector3.new(0.3, 4, 0.3), color = Color3.fromRGB(140, 100, 60), mat = "Wood", life = L })
		local lidOff = false
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local wob = math.sin(t * 40) * st.shake
			local M = S.face(P - side * st.x + UP * 1.5, side) * CFrame.new(wob, 0, 0)
			body.CFrame = M
			nozzle.CFrame = M * CFrame.new(0, 0.2, -1.6) * CFrame.Angles(0, math.pi / 2, 0)
			if not lidOff then
				lid.CFrame = M * CFrame.new(0, 1.15, 0)
			end
			w1.CFrame = M * CFrame.new(-1.2, -1, 0.6)
			w2.CFrame = M * CFrame.new(1.2, -1, 0.6)
			local C = S.face(P + UP * st.card, -d)
			card.CFrame = C * CFrame.new(0, 1.2, 0) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.12)
			eyes[1].CFrame = card.CFrame * CFrame.new(-0.9, 0.8, -0.2)
			eyes[2].CFrame = card.CFrame * CFrame.new(0.9, 0.8, -0.2)
			stick.CFrame = C * CFrame.new(0, -2.5, 0)
			return true
		end, L)
		S.anim(0.5, function(a)
			st.x = 13 - 7 * S.ease.out(a)
		end)
		S.seq({
			{ 0.5, function()
				S.say(body, "COF COF!", cF, 0.6)
				S.show("smoke", P + UP * 1.5, { c = cF, n = 12, r = 5 })
				S.fx("cloud", { c = cF, pos = P + UP, r = 5, time = 2.4 })
				S.warn(P, 4, 0.9, cF)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.anim(0.18, function(a)
					st.card = -6 + 6 * S.ease.back(a)
				end)
				S.show("label", P + UP * 7, { tx = "BU!", c = CARD, size = 1.4 })
				local _, list = S.hit(u, P, 4, 6 * k, { knock = 0, up = 14, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "slow", 1.5)
				end
			end },
			{ 1.9, function()
				st.shake = 0.25
				S.say(body, "TROPPO FUMO!", Color3.fromRGB(255, 120, 60), 0.7)
				S.warn(P, 4.5, 0.75, cF)
			end },
			{ 2.65, function()
				if not u.alive then
					return
				end
				st.shake = 0
				lidOff = true
				S.fly(lid, lid.Position, lid.Position + UP * 9 - side * 3, 0.6, 3)
				S.fade(lid, 0.6)
				local from = nozzle.Position
				local to = P + side * 6 + UP * 1.5
				local puff = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), cf = CFrame.new(from), color = cF, transp = 0.3, life = 0.8 })
				local seen = {}
				local last = from
				S.anim(0.35, function(a)
					if not puff.Parent then
						return
					end
					local p = from:Lerp(to, a)
					puff.CFrame = CFrame.new(p)
					puff.Size = Vector3.new(3, 3, 3) * (1 + a * 1.4)
					S.sweep(u, last, p, 2.4, 6 * k, { knock = 24, up = 6, fx = item.fx, bag = bag }, seen)
					last = p
				end, function()
					S.fade(puff, 0.3)
				end)
				S.show("label", P + UP * 6, { tx = "PUFF!", c = cF, size = 1.3 })
				S.anim(0.3, function(a)
					st.card = -6 * a
				end)
			end },
			{ 3.2, function()
				for _, p in ipairs({ body, nozzle, w1, w2, card, eyes[1], eyes[2], stick }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				fogShow(ps, item)
			end, "macchina_fumo")
		end,
	}
end
