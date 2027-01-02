-- PARADOSSO TEMPORALE (stella L, aura): l'onda di tempo impazzito che confonde resta. In piu' sopra il
-- nemico si capovolge una clessidra, "FLIP!", e accanto a lui sbuca... TE STESSO di cinque secondi fa,
-- trasparente e viola: "EHI! SONO TE, DI PRIMA!". Tu rispondi "MA CHE...?!", e il tuo doppio, per non
-- creare guai, indica il nemico: "E' STATO LUI!" (il cerchio e' l'avviso). "PARADOSSO!": il doppio si
-- accartoccia su se stesso proprio sopra il nemico, che resta stordito e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(160, 80, 240)
	local GOLD = Color3.fromRGB(240, 190, 70)

	local function paradox(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cV = G.fxColor(item.fx, item.colors[1] or VIOLET)
		local cG = item.colors[2] or GOLD
		G.after(0.2, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or S.front(u, 14))
			local toMe = G.flatDir(P, G.pos(u))
			if toMe.Magnitude < 0.1 then
				toMe = Vector3.new(0, 0, 1)
			end
			local side = Vector3.new(-toMe.Z, 0, toMe.X)
			local L = 3
			local glass = S.prop("clock", "hourglass", { cG, cV }, 2.6)
			S.remove(glass, L)
			S.place(glass, CFrame.new(P + UP * 8))
			S.spin(glass, 0.5, 0.4, "x")
			S.show("label", P + UP * 10.5, { tx = "FLIP!", c = cG, size = 0.8 })
			-- il doppio di prima
			local G0 = S.ground(P + side * 3.2)
			local ghost = S.prop("biped", "human", { cV, Color3.fromRGB(230, 200, 255) }, 4.5)
			S.remove(ghost, L)
			for _, p in ipairs(ghost:GetDescendants()) do
				if p:IsA("BasePart") then
					p.Transparency = math.max(p.Transparency, 0.45)
				end
			end
			S.place(ghost, S.face(G0 + UP * 2.25, toMe))
			S.show("ring", G0 + UP * 0.3, { c = cV, r = 2.5, dur = 0.4 })
			S.show("tint", ghost, { c = cV })
			S.seq({
				{ 0.25, function()
					S.say(ghost, "EHI! SONO TE, DI PRIMA!", cV, 0.9)
				end },
				{ 0.8, function()
					if u.alive and u.model then
						S.say(u.model, "MA CHE...?!", cG, 0.6)
					end
				end },
				{ 1.2, function()
					if not (u.alive and ghost.Parent) then
						return
					end
					S.place(ghost, S.face(G0 + UP * 2.25, -side))
					S.pose(ghost, "ArmR", CFrame.Angles(math.rad(-90), 0, 0), 0.2)
					S.say(ghost, "E' STATO LUI!", cV, 0.8)
					S.warn(P, 4, 0.9, cV)
				end },
				{ 1.8, function()
					if ghost.Parent then
						S.show("glitch", ghost, { c = cV })
					end
				end },
				{ 2.1, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "PARADOSSO!", c = cV, size = 1.4 })
					S.show("glyphs", P + UP * 2, { tx = "?!", c = cG, n = 10 })
					if ghost.Parent then
						S.fly(ghost, S.cf(ghost).Position, P + UP * 2, 0.2, 1, function()
							S.fade(ghost, 0.2)
						end, 2)
					end
					if glass.Parent then
						S.fade(glass, 0.3)
					end
					local _, list = S.hit(u, P, 4, 9 * k, { knock = 18, stun = 0.4, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						local t = list[i].u
						if t and t.alive then
							S.status(t, "confuse", 2)
						end
					end
				end },
			})
		end, "paradosso_temporale")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			paradox(ps, item)
		end,
	}
end
