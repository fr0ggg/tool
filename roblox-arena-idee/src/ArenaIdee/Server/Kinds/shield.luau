-- SHIELD: bolla, scudo frontale, cupola per la squadra, specchio che rimanda i colpi.
return function(G)
	local K = {}

	local function weldTo(part, root, offset)
		part.Anchored = false
		part.Massless = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		local w = Instance.new("Weld")
		w.Part0 = root
		w.Part1 = part
		w.C0 = offset or CFrame.new()
		w.Parent = part
	end

	function K.use(u, item, aim, ps)
		local p = item.p
		local mode = p.mode or "bubble"
		local time = p.time or 6
		local hp = p.hp or 160
		local color = item.colors[1]
		if mode == "dome" then
			-- cupola ferma: protegge chi ci sta dentro (alleati compresi)
			local r = 11 * math.sqrt(item.size)
			local center = G.pos(u) - Vector3.new(0, 2.5, 0)
			local sh = { hp = hp, t = G.now() + time, mode = "bubble" }
			local part = G.zonePart(r, color, "ball", 0.35)
			local covered = {}
			G.zone({
				owner = u,
				pos = center,
				r = r,
				time = time,
				every = 0.1,
				visual = part,
				onTick = function(z)
					local inside = {}
					local list = G.allies(u.team, center, r)
					for i = 1, #list do
						local o = list[i].u
						inside[o] = true
						if sh.hp > 0 then
							o.shield = sh
						end
						covered[o] = true
					end
					for o, _ in pairs(covered) do
						if not inside[o] and o.shield == sh then
							o.shield = nil
							covered[o] = nil
						end
					end
					if sh.hp <= 0 then
						G.endZone(z)
					end
				end,
				onEnd = function()
					for o, _ in pairs(covered) do
						if o.shield == sh then
							o.shield = nil
						end
					end
					G.fx("pop", { pos = center, r = r, c = color })
				end,
			})
			return
		end
		local old = u.shield
		if old and old.part then
			old.part:Destroy()
		end
		local sh = { hp = hp, t = G.now() + time, mode = mode }
		local part
		if mode == "front" then
			local h = math.clamp(item.height * item.size, 3, 7)
			part = G.Models.make(item, { height = h })
			part.Parent = u.model
			local root = part.PrimaryPart
			weldTo(root, u.root, CFrame.new(0, -0.2, -2.2) * CFrame.Angles(math.rad(-90), 0, 0)) -- la faccia (+Y della ricetta) guarda avanti
			for _, d in ipairs(part:GetDescendants()) do
				if d:IsA("BasePart") then
					d.CanCollide = false
					d.Massless = true
				end
			end
		else
			part = G.zonePart(3.6 * math.max(1, math.sqrt(item.size)), mode == "reflect" and Color3.fromRGB(220, 240, 255) or color, "ball", 0.35)
			if mode == "reflect" then
				part.Material = Enum.Material.Glass
				part.Transparency = 0.6
			end
			part.Parent = u.model
			weldTo(part, u.root)
		end
		sh.part = part
		sh.onBreak = function()
			G.fx("pop", { pos = G.pos(u), r = 4, c = color })
			if part then
				part:Destroy()
			end
		end
		u.shield = sh
		G.after(time, function()
			if u.shield == sh then
				u.shield = nil
			end
			if part and part.Parent then
				part:Destroy()
			end
		end, "scudo")
	end

	return K
end
