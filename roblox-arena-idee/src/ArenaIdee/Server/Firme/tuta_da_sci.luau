-- TUTA DA SCI (stella S, mount): scivoli di pancia come un pinguino lasciando il ghiaccio, come sempre.
-- Ogni tanto la tuta frena e grida "FA FREDDO, COPRITI!": una TUTONA imbottita vuota, gonfia come un
-- piumone, arriva saltellando a braccia larghe e si infila sul nemico (il cerchio e' l'avviso). "TUTTO
-- IMBACUCCATO!": lui resta rigido a braccia aperte e dondola, poi la tutona cade di pancia, "PINGUINO!",
-- e parte a slittare lungo una pista di ghiaccio portandoselo via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NEON = Color3.fromRGB(40, 170, 255)
	local WHITE = Color3.fromRGB(245, 248, 255)
	local ICE = Color3.fromRGB(190, 235, 255)
	local FACE = Color3.fromRGB(40, 40, 50)

	local function dress(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cN = item.colors[1] or NEON
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cN)
		S.hold(me, 3)
		local P = S.ground(G.pos(t))
		local M = S.ground(S.cf(model).Position)
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.1
		local parts = {
			body = S.part({ shape = "Ball", size = Vector3.new(4.2, 4.2, 4.2), color = cN, mat = "Fabric", life = L }),
			belt = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 4.4, 4.4), color = cW, mat = "Fabric", life = L }),
			hood = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cW, mat = "Fabric", life = L }),
			face = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.7, 1.7), color = FACE, life = L }),
			armL = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.4, 1.4), color = cN, mat = "Fabric", life = L }),
			armR = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.4, 1.4), color = cN, mat = "Fabric", life = L }),
			legL = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1.5, 1.5), color = cW, mat = "Fabric", life = L }),
			legR = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1.5, 1.5), color = cW, mat = "Fabric", life = L }),
		}
		local lane = S.part({ size = Vector3.new(4, 0.2, 16), color = ICE, mat = "Ice", transp = 1, life = L })
		-- pos = punto a terra, flop = caduta di pancia, rock = dondolio, flap = braccia
		local st = { pos = M + d * 3, flop = 0, rock = 0, flap = 0 }
		S.loop(function(dt, tt)
			if not parts.body.Parent or not model.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, st.rock) * CFrame.Angles(st.flop, 0, 0)
			local core = cf * CFrame.new(0, 3.4, 0)
			parts.body.CFrame = core
			parts.belt.CFrame = core * CFrame.new(0, -0.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
			parts.hood.CFrame = core * CFrame.new(0, 2.7, 0)
			parts.face.CFrame = core * CFrame.new(0, 2.7, -1.1) * CFrame.Angles(0, math.pi / 2, 0)
			local ar = 0.15 + st.flap * math.abs(math.sin(tt * 12)) * 0.6
			parts.armL.CFrame = core * CFrame.new(-2.8, 0.6, 0) * CFrame.Angles(0, 0, -ar)
			parts.armR.CFrame = core * CFrame.new(2.8, 0.6, 0) * CFrame.Angles(0, 0, ar)
			parts.legL.CFrame = core * CFrame.new(-1, -2.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
			parts.legR.CFrame = core * CFrame.new(1, -2.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "FA FREDDO, COPRITI!", cN, 0.8)
		S.warn(P, 3.5, 1.05, c)
		st.flap = 1
		local a0 = st.pos
		local mid = a0:Lerp(P, 0.5)
		S.anim(0.4, function(a)
			st.pos = a0:Lerp(mid, a) + UP * (3 * math.sin(a * math.pi))
		end, function()
			S.anim(0.45, function(a)
				st.pos = mid:Lerp(P, a) + UP * (4 * math.sin(a * math.pi))
			end)
		end)
		S.seq({
			{ 1.0, function()
				st.flap = 0
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 9, { tx = "TUTTO IMBACUCCATO!", c = cW, size = 1 })
				S.fx("poof", { c = cW, pos = P + UP * 2, r = 3 })
				S.hit(me, P, 3.5, 4 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
				S.anim(0.8, function(a)
					st.rock = math.sin(a * math.pi * 3) * 0.3
				end)
			end },
			{ 1.3, function()
				lane.Transparency = 0.3
				lane.CFrame = CFrame.lookAt(P + d * 7 + UP * 0.1, P + d * 8 + UP * 0.1)
				S.warn(P, 4, 0.75, c)
				S.say(P + UP * 9, "NON MI PIEGO!", cN, 0.6)
			end },
			{ 1.9, function()
				st.rock = 0
				S.anim(0.15, function(a)
					st.flop = -a * math.pi / 2
				end)
			end },
			{ 2.05, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "PINGUINO!", c = cN, size = 1.3 })
				S.show("props", P + UP, { mode = "cube", c = ICE, n = 8, size = 0.5 })
				S.hit(me, P - d * 2, 4.5, 9 * k, { knock = 30, up = 14, fx = item.fx, bag = rec })
				local p0 = st.pos
				S.anim(0.6, function(a)
					st.pos = p0 + d * 14 * S.ease.out(a)
				end)
			end },
			{ 2.7, function()
				for _, p in pairs(parts) do
					S.fade(p, 0.3)
				end
				S.fade(lane, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 8,
				range = 30,
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return dress(me, t, rec)
				end,
			}
		end,
	}
end
