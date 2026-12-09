-- PITONE (stella F, evocazione): il pitone stritola come sempre, ma ogni tanto FA LA MUTA: si scrolla
-- ("SHHH...") e lascia sul posto la pelle vecchia, trasparente, come esca. Lui invece sparisce sotto terra:
-- una gobba di terra corre verso il nemico e sotto di lui si apre un cerchio (l'avviso). Il pitone sbuca
-- di colpo a bocca spalancata, "SORPRESA!", e lo lancia in aria; poi la pelle vecchia si sbriciola in scaglie.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(125, 90, 55)

	-- nasconde / rimette visibile la creatura vera (si ricorda le trasparenze di prima)
	local function hide(model, on, store)
		local hl = model:FindFirstChild("Owner")
		if hl then
			hl.Enabled = not on
		end
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				if on then
					store[d] = d.Transparency
					d.Transparency = 1
				elseif store[d] then
					d.Transparency = store[d]
				end
			end
		end
	end

	local function molt(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(220, 200, 150)
		local c = G.fxColor(item.fx, c1)
		local R = 4 * math.clamp(item.size or 1, 0.8, 1.5)
		local store = {}
		S.hold(me, 3)
		S.say(model, "SHHH...", c1, 0.6)
		S.show("smoke", model, { c = c1, n = 4 })
		-- la pelle vecchia: una copia trasparente che resta li'
		local skin = S.model(item, { height = S.height(model) })
		S.place(skin, S.cf(model))
		for _, d in ipairs(skin:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Transparency = 0.6
				d.Material = Enum.Material.Glass
				d.CanCollide = false
			end
		end
		S.remove(skin, 3.2)
		local spot
		S.seq({
			{ 0.4, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.fx("uproot", { pos = S.ground(me.pos), r = 2 })
				hide(model, true, store)
				-- la gobba di terra che corre verso il nemico
				local mound = S.part({ shape = "Ball", size = Vector3.new(3, 1.6, 3), color = DIRT, mat = "Ground", life = 1.2 })
				local from = S.ground(me.pos)
				S.anim(0.9, function(a)
					if mound.Parent and t.alive then
						local p = from:Lerp(S.ground(G.pos(t)), S.ease.inOut(a))
						mound.CFrame = CFrame.new(p + UP * (0.2 + math.abs(math.sin(a * 18)) * 0.3))
					end
				end, function()
					S.remove(mound)
				end)
			end },
			{ 1.3, function()
				if not (me.alive and t.alive) then
					return
				end
				spot = S.ground(G.pos(t))
				me.pos = spot
				S.warn(spot, R, 0.7, c)
				S.show("ring", spot, { c = DIRT, r = R })
			end },
			{ 2.0, function()
				if model.Parent then
					hide(model, false, store)
				end
				if not (me.alive and spot and S.alive(rec)) then
					return
				end
				S.pose(model, "Jaw", CFrame.Angles(math.rad(45), 0, 0), 0.1)
				S.pose(model, "Head", CFrame.Angles(math.rad(-30), 0, 0), 0.1)
				S.fx("uproot", { pos = spot, r = R })
				S.show("label", spot + UP * 5, { tx = "SORPRESA!", c = c1, size = 1.2 })
				S.hit(me, spot, R, 10 * k, { knock = 10, up = 45, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.2)
					S.pose(model, "Head", CFrame.new(), 0.2)
				end
			end },
			-- la pelle vecchia si sbriciola in scaglie
			{ 2.6, function()
				if not skin.Parent then
					return
				end
				local at = S.cf(skin).Position
				S.fx("poof", { pos = at, r = 2.5, c = c1 })
				for i = 1, 5 do
					local sc = S.part({ size = Vector3.new(0.6, 0.1, 0.6), color = c1, transp = 0.4, life = 1 })
					local ang = i * math.pi * 2 / 5
					S.fly(sc, at + UP, S.ground(at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3), 0.5, 2, function()
						S.fade(sc, 0.3)
					end, 2)
				end
				S.remove(skin)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 30,
				pause = 3,
				fn = function(me, t)
					return molt(me, t, rec)
				end,
			}
		end,
	}
end
