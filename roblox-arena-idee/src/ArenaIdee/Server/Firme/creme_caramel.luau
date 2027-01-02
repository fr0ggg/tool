-- CREME CARAMEL (stella J, summon): il budino gigante tremolante si para davanti e incassa come sempre.
-- Ogni tanto grida "SI CAPOVOLGE!": sopra il nemico appare uno STAMPO da budino a testa in giu' (la pozza
-- di caramello a terra e' l'avviso) che gli piomba addosso "TONK!" e lo chiude dentro. Un cucchiaione
-- bussa sopra, "TOC! TOC!", lo stampo si alza e il nemico resta dentro un budino che trema, trema...
-- e poi "BOING!": lo sputa in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local METAL = Color3.fromRGB(200, 205, 215)
	local CARAMEL = Color3.fromRGB(170, 95, 30)
	local CREAM = Color3.fromRGB(250, 225, 150)

	local function flip(me, t, rec)
		if rec.stampo or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cA = item.colors[1] or CARAMEL
		local cB = item.colors[2] or CREAM
		local c = G.fxColor(item.fx, cA)
		rec.stampo = true
		S.hold(me, 2.6)
		local P = S.ground(G.pos(t))
		local R = 3.4 * sz
		local H = 5 * sz
		local st = { y = 14 }
		local mold = S.part({ shape = "Cylinder", size = Vector3.new(H, 2 * R, 2 * R), color = METAL, mat = "Metal", life = 3.2 })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2 * R + 1, 2 * R + 1), color = METAL, mat = "Metal", life = 3.2 })
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2 * R, 2 * R), cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = cA, transp = 0.3, life = 3.2 })
		local spoon = S.part({ size = Vector3.new(0.5, 0.3, 6 * sz), color = METAL, mat = "Metal", life = 3.2, transp = 1 })
		local bowl = S.part({ shape = "Ball", size = Vector3.new(1.8, 0.7, 2.4) * sz, color = METAL, mat = "Metal", life = 3.2, transp = 1 })
		S.loop(function()
			if not mold.Parent then
				return false
			end
			local cf = CFrame.new(P + UP * (st.y + H / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			mold.CFrame = cf
			rim.CFrame = cf * CFrame.new(-H / 2, 0, 0)
			return S.alive(rec)
		end, 3.2)
		S.say(me.model, "SI CAPOVOLGE!", cA, 0.9)
		S.warn(P, R, 0.9, c)
		S.seq({
			{ 0.9, function()
				S.anim(0.15, function(a)
					st.y = 14 * (1 - a * a)
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * (H + 3), { tx = "TONK!", c = METAL, size = 1.2 })
					S.fx("thud", { pos = P, r = R })
					S.hit(me, P, R, 5 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = rec })
				end)
			end },
			-- il cucchiaione bussa due volte
			{ 1.15, function()
				spoon.Transparency = 0
				bowl.Transparency = 0
				S.anim(0.6, function(a)
					if not spoon.Parent then
						return
					end
					local tilt = 0.5 * math.abs(math.sin(a * math.pi * 2))
					local hinge = CFrame.new(P + UP * (H + 0.6) + Vector3.new(R + 4 * sz, 0, 0)) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(tilt, 0, 0)
					spoon.CFrame = hinge * CFrame.new(0, 0, -3 * sz)
					bowl.CFrame = hinge * CFrame.new(0, 0, -6 * sz)
				end)
				S.show("label", P + UP * (H + 4), { tx = "TOC!", c = cB, size = 0.9 })
				G.after(0.3, function()
					S.show("label", P + UP * (H + 5), { tx = "TOC!", c = cB, size = 0.9 })
					S.shake(P, 0.3)
				end, "creme toc")
			end },
			-- lo stampo si alza: dentro c'e' il budino col nemico
			{ 1.8, function()
				S.fade(spoon, 0.3)
				S.fade(bowl, 0.3)
				if not (me.alive and S.alive(rec)) then
					return
				end
				local jelly = S.part({ shape = "Cylinder", size = Vector3.new(H, 2 * R - 0.4, 2 * R - 0.4), color = cB, transp = 0.45, life = 1.4 })
				local top = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2 * R - 0.6, 2 * R - 0.6), color = cA, transp = 0.2, life = 1.4 })
				S.anim(0.35, function(a)
					st.y = 16 * a * a
				end, function()
					S.fade(mold, 0.4)
					S.fade(rim, 0.4)
				end)
				S.warn(P, R, 0.6, c)
				S.say(P + UP * (H + 2), "TREMA... TREMA...", cA, 0.6)
				S.anim(0.6, function(a)
					local w = 1 + math.sin(a * 40) * 0.12 * (1 - a * 0.5)
					local hh = H * (2 - w)
					if jelly.Parent then
						jelly.Size = Vector3.new(hh, (2 * R - 0.4) * w, (2 * R - 0.4) * w)
						jelly.CFrame = CFrame.new(P + UP * hh / 2) * CFrame.Angles(0, 0, math.pi / 2)
						top.CFrame = CFrame.new(P + UP * hh) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * (H + 3), { tx = "BOING!", c = cB, size = 1.3 })
					S.fx("pop", { c = cB, pos = P + UP * 2, r = R })
					S.hit(me, P, R + 0.4, 6 * k, { knock = 12, up = 32, fx = item.fx, bag = rec })
					S.fade(jelly, 0.4)
					S.fade(top, 0.4)
					S.fade(puddle, 0.5)
				end)
			end },
			{ 2.7, function()
				rec.stampo = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 2.6,
				next = G.now() + 0.8,
				fn = function(me, t)
					return flip(me, t, rec)
				end,
			}
		end,
	}
end
