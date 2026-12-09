-- ESPLOSIONE (stella C, potere): dopo il BOOM normale ti restano i capelli dritti e fumanti
-- ("...CHE BOTTA!"). Sopra di te sale un fungo di fumo: il gambo si allunga e la cappella si gonfia.
-- Poi dal fungo si staccano le lettere da fumetto K-A-B-O-O-M, blocchi gialli che piovono una dopo
-- l'altra sui nemici vicini (ognuna col suo cerchio a terra) e scoppiano col loro "suono" scritto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 50)
	local SMOKE = Color3.fromRGB(110, 105, 100)
	local HAIR = Color3.fromRGB(40, 30, 25)
	local WORD = { "K", "A", "B", "O", "O", "M" }

	-- una lettera grande attaccata al blocco
	local function letter(part, ch, c)
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.new(0, 70, 0, 70)
		bb.AlwaysOnTop = true
		bb.MaxDistance = 200
		bb.Adornee = part
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(1, 0, 1, 0)
		l.Font = Enum.Font.FredokaOne
		l.TextScaled = true
		l.Text = ch
		l.TextColor3 = c
		l.TextStrokeTransparency = 0
		l.Parent = bb
		bb.Parent = part
	end

	local function boom(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or YELLOW)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)

		-- 1) capelli dritti e fumanti
		local hair = {}
		for i = 1, 5 do
			hair[i] = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.2, 0.5), color = HAIR, life = 3.2 })
		end
		S.say(u.model, "...CHE BOTTA!", c, 1.2)
		S.show("smoke", u, { c = SMOKE, n = 6 })
		S.anim(3, function(a)
			if not (u.alive and u.root) then
				return
			end
			local head = u.root.Position + UP * 2.4
			for i = 1, 5 do
				if hair[i].Parent then
					local ang = (i - 3) * 0.45
					hair[i].CFrame = CFrame.new(head) * CFrame.Angles(0, (i - 3) * 0.6, ang + math.sin(a * 30 + i) * 0.08) * CFrame.new(0, 0.6, 0)
				end
			end
		end, function()
			for i = 1, 5 do
				S.remove(hair[i])
			end
		end)

		-- 2) il fungo di fumo sale sopra di te
		local base = S.ground(G.pos(u))
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.5, 2.5), color = SMOKE, transp = 0.2, life = 3.5 })
		local cap = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = Color3.fromRGB(255, 140, 50), transp = 0.1, life = 3.5 })
		local H = 12 * sz
		S.anim(0.9, function(a)
			local e = S.ease.out(a)
			local h = H * e
			if stem.Parent then
				stem.Size = Vector3.new(math.max(0.5, h), 2.5 + e, 2.5 + e)
				stem.CFrame = CFrame.new(base + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
				local d = 2 + 7 * sz * e
				cap.Size = Vector3.new(d, d * 0.6, d)
				cap.CFrame = CFrame.new(base + UP * (h + 1))
				cap.Color = Color3.fromRGB(255, 140, 50):Lerp(SMOKE, a)
			end
		end)
		local top = base + UP * (H + 1)

		-- 3) le lettere si staccano e piovono sui nemici
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", top + UP * 3, { tx = "KABOOM!", c = c })
				local foes = G.targets(u.team, base, 30)
				for i = 1, #WORD do
					local land
					local f = foes[((i - 1) % math.max(1, math.min(#foes, 3))) + 1]
					if f then
						local off = Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * (1 + (i % 2))
						land = S.ground(G.pos(f.u) + off)
					else
						local ang = i * math.pi / 3
						land = S.ground(base + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 9)
					end
					S.seq({
						{ (i - 1) * 0.18, function()
							if not u.alive then
								return
							end
							S.warn(land, 3, 0.7, c)
							local blk = S.part({ size = Vector3.new(1.6, 1.6, 0.6), color = YELLOW, neon = true, life = 1.2 })
							letter(blk, WORD[i], Color3.fromRGB(230, 40, 30))
							S.fly(blk, top, land + UP * 0.8, 0.7, 5, function()
								S.remove(blk)
								S.fx("pop", { pos = land, r = 3, c = c })
								S.show("label", land + UP * 2, { tx = WORD[i] .. "!", c = YELLOW, dur = 0.7 })
								if u.alive then
									S.hit(u, land, 3, 5 * k, { knock = 30, fx = item.fx, bag = bag })
								end
							end, 2)
						end },
					})
				end
			end },
			{ 2.4, function()
				if stem.Parent then
					S.fade(stem, 0.8)
					S.fade(cap, 0.8)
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
			boom(ps, item)
		end,
	}
end
