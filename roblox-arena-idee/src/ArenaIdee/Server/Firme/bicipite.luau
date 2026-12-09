-- BICIPITE (stella K, buff): mostri i muscoli e ti gonfi tutto come sempre. In piu' fra te e il nemico
-- spunta un tavolino da BRACCIO DI FERRO: il tuo braccione col bicipite che pulsa stringe la mano a un
-- braccio fantasma del nemico. Tremano tutti e due ("NNNGH!") mentre sopra si riempie la barra della forza
-- e dalla sua parte si accende il cerchio. Poi "SBAM!": lo schiacci giu' e l'onda lo sbalza via. "VINTO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local GHOST = Color3.fromRGB(170, 190, 230)
	local SKIN = Color3.fromRGB(235, 180, 140)

	local function wrestle(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SKIN
		local cR = item.colors[2] or Color3.fromRGB(220, 50, 50)
		local c = G.fxColor(item.fx, cR)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local M = A + (P - A) * 0.55
		local top = 3
		local L = 3.6
		local a0 = 0.45
		local cf0 = CFrame.lookAt(M, M + d)
		local st = { phi = 0, shake = 0, pump = 0, y = -6 }
		local T = 3.2
		local board = S.part({ size = Vector3.new(4, 0.5, 6), color = WOOD, mat = "Wood", life = T })
		local leg = S.part({ size = Vector3.new(1.2, top, 1.2), color = WOOD, mat = "Wood", life = T })
		local myArm = S.part({ size = Vector3.new(1.4, L, 1.4), color = cS, life = T })
		local myUp = S.part({ size = Vector3.new(1.5, 1.5, 3.4), color = cS, life = T })
		local bicep = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cS, life = T })
		local hand = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.9, 1.9), color = cS, life = T })
		local gArm = S.part({ size = Vector3.new(1.3, L, 1.3), color = GHOST, transp = 0.45, life = T })
		local gUp = S.part({ size = Vector3.new(1.4, 1.4, 3.2), color = GHOST, transp = 0.45, life = T })
		S.loop(function(dt, t)
			if not board.Parent then
				return false
			end
			local wob = math.sin(t * 45) * 0.06 * st.shake
			local base = cf0 * CFrame.new(0, st.y, 0)
			board.CFrame = base * CFrame.new(0, top, 0)
			leg.CFrame = base * CFrame.new(0, top / 2, 0)
			local eMe = base * CFrame.new(0, top + 0.4, 1.6)
			local eHim = base * CFrame.new(0, top + 0.4, -1.6)
			local cm = eMe * CFrame.Angles(-(a0 + st.phi + wob), 0, 0)
			myArm.CFrame = cm * CFrame.new(0, L / 2, 0)
			hand.CFrame = cm * CFrame.new(0, L, 0)
			myUp.CFrame = eMe * CFrame.new(0, 0.6, 1.6) * CFrame.Angles(0.35, 0, 0)
			local b = 2 + 0.6 * st.pump * (0.5 + 0.5 * math.sin(t * 14))
			bicep.Size = Vector3.new(b, b, b)
			bicep.CFrame = eMe * CFrame.new(0, 1.5, 1.4)
			local cg = eHim * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(-(a0 - st.phi - wob), 0, 0)
			gArm.CFrame = cg * CFrame.new(0, L / 2, 0)
			gUp.CFrame = eHim * CFrame.new(0, 0.6, -1.6) * CFrame.Angles(-0.35, 0, 0)
			return t < T - 0.05
		end, T)
		S.anim(0.3, function(a)
			st.y = -6 + 6 * S.ease.out(a)
		end)
		S.show("label", M + UP * 9, { tx = "BRACCIO DI FERRO!", c = cR, size = 1.1 })
		S.show("meter", M + UP * 6, { tx = "FORZA", c = cR, dur = 1.2 })
		S.warn(P, 5, 1.3, c)
		S.seq({
			{ 0.3, function()
				st.shake = 1
				st.pump = 1
				S.say(myArm, "NNNGH!", cR, 0.8)
				S.anim(0.9, function(a)
					st.phi = math.sin(a * math.pi * 3) * 0.15
				end)
			end },
			{ 1.3, function()
				st.shake = 0
				S.anim(0.15, function(a)
					st.phi = (math.pi / 2 - a0 - 0.05) * a
				end)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				local Q = M + d * 3
				S.show("label", Q + UP * 7, { tx = "SBAM!", c = cS, size = 1.4 })
				S.fx("thud", { pos = Q, r = 4 })
				S.show("ring", Q + UP * 0.5, { c = cR, r = 6 })
				S.shake(Q, 1.2)
				S.hit(u, P, 5.5, 9 * k, { knock = 30, up = 12, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 1.8, function()
				st.pump = 1.5
				S.say(bicep, "VINTO!", cR, 0.8)
				S.show("confetti", M + UP * 5, { c = cR, c2 = cS, n = 14 })
			end },
			{ 2.6, function()
				S.anim(0.4, function(a)
					st.y = -6 * a
				end)
				S.fade(gArm, 0.3)
				S.fade(gUp, 0.3)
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
				wrestle(ps, item)
			end, "bicipite")
		end,
	}
end
