-- NERVOSO (stella O, move): scatti di qua e di la' per il nervoso, come sempre. Al primo scatto e poi ogni
-- tre hai proprio i NERVI A FIOR DI PELLE: dalla tua mano parte un grosso elastico giallo che si aggancia
-- al nemico con un anello. Si tende tremando sempre di piu', "TESO..." "TESISSIMO!", e diventa rosso
-- (il cerchio sotto di lui e' l'avviso). Poi "TWANG!": l'elastico schiocca, lo frusta e gli fa venire
-- il tic nervoso anche a lui, che per un attimo non sa piu' dove andare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 40)
	local RED = Color3.fromRGB(235, 60, 40)
	local count = setmetatable({}, { __mode = "k" })

	local function snap(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YELLOW
		local c = G.fxColor(item.fx, cY)
		local L = 1.6
		local P = S.ground(G.pos(e))
		local band = S.part({ size = Vector3.new(0.35, 0.35, 1), color = cY, mat = "Fabric", life = L })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.2, 3.2), color = cY, mat = "Fabric", transp = 0.1, life = L })
		local knot = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cY, mat = "Fabric", life = L })
		local st = { amp = 0.1, tense = 0 }
		S.loop(function(dt, t)
			if not band.Parent then
				return false
			end
			if not (u.alive and u.root) then
				return false
			end
			local a = u.root.Position + u.root.CFrame.RightVector * 1.2
			local b = P + UP * 2.5
			local d = b - a
			local side = d:Cross(UP)
			side = side.Magnitude > 0.01 and side.Unit or Vector3.new(1, 0, 0)
			local mid = (a + b) / 2 + side * math.sin(t * 70) * st.amp
			band.Size = Vector3.new(0.35 - 0.15 * st.tense, 0.35 - 0.15 * st.tense, d.Magnitude)
			band.CFrame = CFrame.lookAt(mid, b)
			band.Color = cY:Lerp(RED, st.tense)
			ring.CFrame = CFrame.new(b) * CFrame.Angles(0, 0, math.pi / 2)
			knot.CFrame = CFrame.new(a)
			return true
		end, L)
		S.say(u.model, "TESO...", cY, 0.4)
		S.warn(P, 3, 0.75, c)
		S.show("glyphs", G.pos(u) + UP * 3, { tx = "!", c = RED, n = 4, mode = "burst" })
		S.anim(0.7, function(a)
			st.amp = 0.1 + a * 0.5
			st.tense = a
		end)
		G.after(0.4, function()
			if band.Parent then
				S.say(band, "TESISSIMO!", RED, 0.35)
			end
		end, "nervoso teso")
		G.after(0.78, function()
			if not (u.alive and u.root and band.Parent) then
				return
			end
			local a = u.root.Position
			S.remove(band)
			S.remove(knot)
			S.fx("line", { c = c, from = a + UP, to = P + UP * 2, w = 0.6 })
			S.show("label", P + UP * 6, { tx = "TWANG!", c = RED, size = 1.2 })
			S.show("glyphs", P + UP * 4, { tx = "~", c = cY, n = 5, mode = "burst" })
			S.line(u, a, P + UP * 2, 2.5, 7 * k, { knock = 22, stun = 0.3, fx = item.fx, bag = bag })
			local _, got = S.hit(u, P, 3, 0, { knock = 0, bag = bag })
			for i = 1, #got do
				S.status(got[i].u, "confuse", 0.9, 1, u)
			end
			S.anim(0.4, function(x)
				if ring.Parent then
					ring.Size = Vector3.new(0.4, 3.2 + x * 3, 3.2 + x * 3)
				end
			end)
			S.fade(ring, 0.45)
		end, "nervoso twang")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			count[ps] = (count[ps] or 0) + 1
			if count[ps] % 3 ~= 1 then
				return
			end
			G.after(0.1, function()
				snap(ps, item)
			end, "nervoso")
		end,
	}
end
