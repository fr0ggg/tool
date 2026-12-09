-- SMARTWATCH (stella S, buff): l'orologio che ti rimette in forma piano piano resta. In piu' sopra di te si
-- apre il quadrante gigante e misura il battito: da te parte una riga verde per terra, il TRACCIATO DEL
-- CUORE, fino al nemico. A ogni "BIP" una gobbetta corre lungo la riga e, arrivata sotto di lui, schizza su
-- come un picco: "80 BPM", "120 BPM" e "180 BPM!!", sempre piu' alta (il cerchio avvisa). Alla fine il
-- quadrante fa un cuoricino: "BATTITO OK!", e ti regala un po' di vita.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(25, 25, 30)
	local LINE = Color3.fromRGB(90, 255, 120)
	local HEART = Color3.fromRGB(255, 70, 100)

	local function beat(ps, item)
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
		local cD = item.colors[1] or DARK
		local cL = item.colors[2] or LINE
		local c = G.fxColor(item.fx, cL)
		local L = 3.6
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = d:Cross(UP).Unit
		local A = O + d * 2
		local Z = P + d * 5
		local len = (Z - A).Magnitude
		-- quadrante sopra la testa e cinturino
		local W = G.pos(u) + UP * 7
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 4, 4), color = cD, life = L, cf = CFrame.lookAt(W, W - d) * CFrame.Angles(0, math.pi / 2, 0) })
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3.4, 3.4), color = cL, neon = true, transp = 0.4, life = L, cf = CFrame.lookAt(W - d * 0.35, W - d) * CFrame.Angles(0, math.pi / 2, 0) })
		local strapT = S.part({ size = Vector3.new(2.2, 2.4, 0.4), color = cD, life = L, cf = CFrame.lookAt(W + UP * 2.8, W + UP * 2.8 - d) })
		local strapB = S.part({ size = Vector3.new(2.2, 2.4, 0.4), color = cD, life = L, cf = CFrame.lookAt(W - UP * 2.8, W - UP * 2.8 - d) })
		local heart = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = HEART, neon = true, life = L, cf = CFrame.new(W - d * 0.5) })
		local line = S.part({ size = Vector3.new(0.3, 0.15, 0.1), color = cL, neon = true, life = L })
		S.anim(0.3, function(a)
			local l = math.max(0.1, len * a)
			line.Size = Vector3.new(0.3, 0.15, l)
			line.CFrame = CFrame.lookAt(A + d * (l / 2) + UP * 0.1, A + d * l + UP * 0.1)
		end)
		S.say(face, "MISURO IL BATTITO...", cL, 0.8)
		-- disegna la gobba (due stecche a "^") in x lungo la riga, alta h
		local function peak(l1, l2, x, h)
			local w = 0.9 + h * 0.15
			local base = A + d * x + UP * 0.1
			local top = base + UP * h
			local a, b = base - d * w, base + d * w
			l1.Size = Vector3.new(0.3, 0.3, (top - a).Magnitude)
			l1.CFrame = CFrame.lookAt((a + top) / 2, top)
			l2.Size = Vector3.new(0.3, 0.3, (top - b).Magnitude)
			l2.CFrame = CFrame.lookAt((b + top) / 2, top)
		end
		local xP = (P - A):Dot(d)
		local BEATS = {
			{ t = 0.3, h = 3, dmg = 3, up = 6, tx = "80 BPM" },
			{ t = 1.05, h = 5, dmg = 3, up = 8, tx = "120 BPM" },
			{ t = 1.8, h = 9, dmg = 8, up = 16, tx = "180 BPM!!" },
		}
		for i = 1, #BEATS do
			local b = BEATS[i]
			G.after(b.t - 0.25, function()
				S.warn(P, 2.6 + i * 0.4, 0.7, c)
			end, "smartwatch avviso")
			G.after(b.t, function()
				if not u.alive then
					return
				end
				S.say(face, "BIP!", HEART, 0.4)
				S.anim(0.12, function(a)
					heart.Size = Vector3.new(1, 1, 1) * (1.2 + 0.6 * math.sin(a * math.pi))
				end)
				local l1 = S.part({ size = Vector3.new(0.3, 0.3, 1), color = cL, neon = true, life = 1 })
				local l2 = S.part({ size = Vector3.new(0.3, 0.3, 1), color = cL, neon = true, life = 1 })
				S.anim(0.4, function(a)
					peak(l1, l2, xP * a, 1)
				end, function()
					S.anim(0.1, function(a)
						peak(l1, l2, xP, 1 + (b.h - 1) * a)
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * (b.h + 2), { tx = b.tx, c = (i == 3) and HEART or cL, size = 0.8 + i * 0.2 })
						S.hit(u, P, 2.6 + i * 0.4, b.dmg * k, { knock = 4 + i * 4, up = b.up, fx = item.fx, bag = bag })
						if i == 3 then
							S.fx("pop", { c = HEART, pos = P + UP * 2, r = 3.5 })
						end
						S.anim(0.2, function(a)
							peak(l1, l2, xP + (len - xP) * a, b.h * (1 - a) + 0.2)
						end, function()
							S.fade(l1, 0.15)
							S.fade(l2, 0.15)
						end)
					end)
				end)
			end, "smartwatch bip")
		end
		G.after(2.75, function()
			if not u.alive then
				return
			end
			S.say(face, "BATTITO OK!", HEART, 0.7)
			S.show("glyphs", W, { tx = "+", c = HEART, n = 6, mode = "rise" })
			G.heal(u, 5, u)
			S.fx("heal", { amt = 5, pos = G.pos(u) + UP * 2 })
		end, "smartwatch ok")
		G.after(3.2, function()
			for _, p in ipairs({ face, glass, strapT, strapB, heart, line }) do
				S.fade(p, 0.3)
			end
		end, "smartwatch fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				beat(ps, item)
			end, "smartwatch")
		end,
	}
end
